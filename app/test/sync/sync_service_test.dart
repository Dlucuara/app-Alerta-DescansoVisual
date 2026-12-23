import 'dart:async';

import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/data/break_repository.dart';
import 'package:descansovisual/data/database.dart';
import 'package:descansovisual/sync/sync_backend.dart';
import 'package:descansovisual/sync/sync_codec.dart';
import 'package:descansovisual/sync/sync_service.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_sync_backend.dart';

/// One device: its database, repository, connection and sync.
class Device {
  Device(FakeSyncServer server, {String? email})
    : db = AppDatabase(NativeDatabase.memory()) {
    repo = BreakRepository(db, now: () => clock);
    backend = FakeSyncBackend(server, email: email);
    sync = SyncService(
      repo: repo,
      backend: backend,
      now: () => clock,
      // Tests call sync() themselves.
      debounce: const Duration(hours: 1),
      refreshEvery: const Duration(hours: 1),
      retryAfter: const Duration(hours: 1),
    );
  }

  final AppDatabase db;
  late final BreakRepository repo;
  late final FakeSyncBackend backend;
  late final SyncService sync;
  DateTime clock = DateTime(2026, 12, 11, 9);

  Future<void> close() async {
    await sync.dispose();
    await db.close();
  }
}

const email = 'david@example.com';

BreakSettings withInterval(int minutes) {
  const s = BreakSettings();
  return s.copyWith(
    activeBreak: s.activeBreak.copyWith(interval: Duration(minutes: minutes)),
  );
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late FakeSyncServer server;
  late Device pc;
  late Device phone;

  setUp(() {
    server = FakeSyncServer();
    pc = Device(server, email: email);
    phone = Device(server, email: email);
  });

  tearDown(() async {
    await pc.close();
    await phone.close();
  });

  test('a change on one device reaches the other', () async {
    await pc.repo.saveSettings(withInterval(45));
    await pc.repo.saveSchedulerState(
      SchedulerState(lastActiveBreakAt: DateTime(2026, 12, 11, 9)),
    );
    await pc.sync.sync();
    expect(pc.sync.status.phase, SyncPhase.synced);
    expect((await pc.repo.settingsForSync())!.pending, isFalse);

    final changes = expectLater(phone.sync.remoteChanges, emits(null));
    await phone.sync.sync();
    await changes;
    expect(
      (await phone.repo.loadSettings()).activeBreak.interval,
      const Duration(minutes: 45),
    );
    expect(
      (await phone.repo.loadSchedulerState()).lastActiveBreakAt,
      DateTime(2026, 12, 11, 9),
    );
    // Stored as the server's, so it is not uploaded back.
    expect((await phone.repo.settingsForSync())!.pending, isFalse);
  });

  test('the newest change wins, even if the older one uploads later', () async {
    // The phone changes at 9:00 while offline; the PC at 9:05.
    await phone.repo.saveSettings(withInterval(90));
    phone.backend.offline = true;
    await phone.sync.sync();
    expect(phone.sync.status.phase, SyncPhase.failed);

    pc.clock = DateTime(2026, 12, 11, 9, 5);
    await pc.repo.saveSettings(withInterval(45));
    await pc.sync.sync();

    phone.backend.offline = false;
    await phone.sync.sync();
    expect(
      (await phone.repo.loadSettings()).activeBreak.interval,
      const Duration(minutes: 45),
    );
    expect((await phone.repo.settingsForSync())!.pending, isFalse);
  });

  test('a newer local change replaces the server one', () async {
    await pc.repo.saveSettings(withInterval(45));
    await pc.sync.sync();
    phone.clock = DateTime(2026, 12, 11, 9, 10);
    await phone.repo.saveSettings(withInterval(90));
    await phone.sync.sync();
    await pc.sync.sync();
    expect(
      (await pc.repo.loadSettings()).activeBreak.interval,
      const Duration(minutes: 90),
    );
  });

  test('data saved before sync existed is uploaded on first sync', () async {
    await pc.repo.applyRemoteSettings(
      withInterval(50),
      DateTime.fromMillisecondsSinceEpoch(0),
    );
    await pc.sync.sync();
    expect(server.docs[SyncDoc.settings]!.changedAt, pc.clock);

    // The phone's own pre-sync settings lose to the uploaded ones.
    await phone.repo.applyRemoteSettings(
      withInterval(100),
      DateTime.fromMillisecondsSinceEpoch(0),
    );
    await phone.sync.sync();
    expect(
      (await phone.repo.loadSettings()).activeBreak.interval,
      const Duration(minutes: 50),
    );
  });

  test(
    'history is shared and a break both devices showed counts once',
    () async {
      final at = DateTime(2026, 12, 11, 10, 5);
      await pc.repo.addEvent(
        BreakEvent(
          kind: BreakKind.active,
          outcome: BreakOutcome.completed,
          at: at,
        ),
      );
      // The phone showed the same break and finished it a second later.
      await phone.repo.addEvent(
        BreakEvent(
          kind: BreakKind.active,
          outcome: BreakOutcome.completed,
          at: at.add(const Duration(seconds: 1)),
        ),
      );
      await phone.repo.addEvent(
        BreakEvent(
          kind: BreakKind.active,
          outcome: BreakOutcome.snoozed,
          at: DateTime(2026, 12, 11, 11),
        ),
      );
      await pc.sync.sync();
      await phone.sync.sync();
      await pc.sync.sync();
      expect(server.events, hasLength(3));
      final pcDay = await pc.repo.eventsOn(at);
      expect(pcDay.map((e) => e.outcome), [
        BreakOutcome.completed,
        BreakOutcome.snoozed,
      ]);
      expect(await phone.repo.eventsOn(at), hasLength(2));
      expect(await pc.repo.unsyncedEvents(), isEmpty);
    },
  );

  test(
    'signing in uploads this device history and follows the account',
    () async {
      final laptop = Device(server);
      addTearDown(laptop.close);
      await laptop.repo.addEvent(
        BreakEvent(
          kind: BreakKind.micro,
          outcome: BreakOutcome.completed,
          at: DateTime(2026, 12, 11, 8),
        ),
      );
      laptop.sync.start();
      expect(laptop.sync.status.phase, SyncPhase.signedOut);

      await laptop.sync.sendCode(email);
      await expectLater(
        laptop.sync.verifyCode(email, '000000'),
        throwsA(anything),
      );
      await laptop.sync.verifyCode(email, server.codes[email]!);
      await laptop.sync.whenIdle();
      expect(laptop.sync.status.phase, SyncPhase.synced);
      expect(laptop.sync.status.email, email);
      expect(server.events, hasLength(1));

      await laptop.sync.signOut();
      expect(laptop.sync.status.phase, SyncPhase.signedOut);
    },
  );

  test(
    'a sync that fails after the account is deleted stays signed out',
    () async {
      pc.sync.start();
      await pc.sync.whenIdle();
      final gate = Completer<void>();
      pc.backend.eventsGate = gate.future;
      final syncing = pc.sync.sync();
      await pumpEventQueue();

      await pc.sync.deleteAccount();
      expect(pc.sync.status.phase, SyncPhase.signedOut);
      gate.completeError(StateError('the account is gone'));
      await syncing;
      await pc.sync.whenIdle();
      expect(pc.sync.status.phase, SyncPhase.signedOut);
      expect(server.docs, isEmpty);
    },
  );

  test('an uploaded change is pushed to the other devices', () async {
    final pushing = SyncService(
      repo: phone.repo,
      backend: phone.backend,
      now: () => phone.clock,
      pushToken: () async => 'phone-token',
      debounce: const Duration(hours: 1),
      refreshEvery: const Duration(hours: 1),
      retryAfter: const Duration(hours: 1),
    );
    addTearDown(pushing.dispose);
    await pushing.sync();
    expect(server.tokens, {await phone.repo.deviceId(): 'phone-token'});

    // A change on the PC wakes the phone, not the PC itself.
    await pc.repo.saveSchedulerState(
      SchedulerState(lastActiveBreakAt: DateTime(2026, 12, 11, 9)),
    );
    await pc.sync.sync();
    await pc.sync.whenIdle();
    expect(server.pushes, hasLength(1));
    final (to, payload) = server.pushes.single;
    expect(to, await phone.repo.deviceId());
    expect((payload['next']! as Map)['kind'], 'active');

    // Downloading a change does not push it again.
    await pushing.sync();
    await pushing.whenIdle();
    expect(server.pushes, hasLength(1));
  });

  test('signing out stops the account waking this device', () async {
    String? account = 'unset';
    final pushing = SyncService(
      repo: phone.repo,
      backend: phone.backend,
      now: () => phone.clock,
      pushToken: () async => 'phone-token',
      pushAccount: (id) async => account = id,
      debounce: const Duration(hours: 1),
      refreshEvery: const Duration(hours: 1),
      retryAfter: const Duration(hours: 1),
    );
    addTearDown(pushing.dispose);
    pushing.start();
    await pushing.whenIdle();
    expect(account, phone.backend.userId);
    expect(server.tokens, {await phone.repo.deviceId(): 'phone-token'});

    await pushing.signOut();
    expect(account, isNull);
    expect(server.tokens, isEmpty);

    // Signing in again saves the token again.
    await pushing.sendCode(email);
    await pushing.verifyCode(email, server.codes[email]!);
    await pushing.whenIdle();
    expect(account, phone.backend.userId);
    expect(server.tokens, {await phone.repo.deviceId(): 'phone-token'});
  });

  test('knows whether the account has a phone', () async {
    expect(pc.sync.phoneLinked, isFalse); // Not started: signed out.
    pc.backend.offline = true;
    pc.sync.start();
    await pc.sync.whenIdle();
    // Not known yet: assumes there is one.
    expect(pc.sync.phoneLinked, isTrue);

    pc.backend.offline = false;
    await pc.sync.sync();
    expect(pc.sync.phoneLinked, isFalse);

    server.tokens[await phone.repo.deviceId()] = 'phone-token';
    await pc.sync.sync();
    expect(pc.sync.phoneLinked, isTrue);
    // Offline later: keeps what it knew.
    pc.backend.offline = true;
    await pc.sync.sync();
    expect(pc.sync.phoneLinked, isTrue);

    pc.backend.offline = false;
    await pc.sync.signOut();
    expect(pc.sync.phoneLinked, isFalse);
  });

  test('signing out offline still stops following pushes', () async {
    String? account = 'unset';
    final pushing = SyncService(
      repo: phone.repo,
      backend: phone.backend,
      now: () => phone.clock,
      pushAccount: (id) async => account = id,
      debounce: const Duration(hours: 1),
      refreshEvery: const Duration(hours: 1),
      retryAfter: const Duration(hours: 1),
    );
    addTearDown(pushing.dispose);
    pushing.start();
    await pushing.whenIdle();
    phone.backend.offline = true;
    await pushing.signOut();
    expect(account, isNull);
    expect(pushing.status.phase, SyncPhase.signedOut);
  });

  test('a change heard by realtime applies without downloading', () async {
    phone.sync.start();
    await phone.sync.whenIdle();
    final changes = expectLater(phone.sync.remoteChanges, emits(null));
    await pc.repo.saveSchedulerState(
      SchedulerState(lastActiveBreakAt: DateTime(2026, 12, 11, 9, 30)),
    );
    await pc.sync.sync();
    // No phone.sync.sync(): the realtime row is enough.
    await changes;
    expect(
      (await phone.repo.loadSchedulerState()).lastActiveBreakAt,
      DateTime(2026, 12, 11, 9, 30),
    );
  });

  test(
    'a change missed while realtime was down arrives on reconnect',
    () async {
      phone.sync.start();
      await phone.sync.whenIdle();
      // Stored on the server while the phone was not listening: no
      // realtime row reaches it.
      final missed = SchedulerState(pausedAt: DateTime(2026, 12, 11, 9, 40));
      server.docs[SyncDoc.schedulerState] = (
        data: Map<String, dynamic>.from(schedulerStateToJson(missed)),
        changedAt: DateTime(2026, 12, 11, 9, 40),
      );
      expect((await phone.repo.loadSchedulerState()).pausedAt, isNull);

      phone.backend.reconnect();
      await phone.sync.whenIdle();
      expect(
        (await phone.repo.loadSchedulerState()).pausedAt,
        DateTime(2026, 12, 11, 9, 40),
      );
    },
  );

  test('a failed token refresh does not sign out or fail', () async {
    phone.sync.start();
    await phone.sync.whenIdle();
    // Unhandled, this error would fail the test.
    phone.backend.accountError(StateError('refresh failed: offline'));
    await pumpEventQueue();
    expect(phone.sync.status.phase, SyncPhase.synced);
    expect(phone.sync.status.email, email);
  });

  test('a slow history download holds back no change', () async {
    phone.sync.start();
    await phone.sync.whenIdle();
    final gate = Completer<void>();
    pc.backend.eventsGate = gate.future;
    phone.backend.eventsGate = gate.future;
    addTearDown(() {
      if (!gate.isCompleted) gate.complete();
    });
    final syncing = phone.sync.sync();

    // The PC's upload and the phone's realtime row both go through while
    // the phone's history download (and the PC's) is still waiting.
    final changes = expectLater(phone.sync.remoteChanges, emits(null));
    await pc.repo.saveSchedulerState(
      SchedulerState(pausedAt: DateTime(2026, 12, 11, 9)),
    );
    unawaited(pc.sync.sync());
    await changes;
    expect(
      (await phone.repo.loadSchedulerState()).pausedAt,
      DateTime(2026, 12, 11, 9),
    );
    gate.complete();
    await syncing;
  });

  test('an older server value never replaces a newer one here', () async {
    final newer = DateTime(2026, 12, 11, 10);
    expect(await pc.repo.applyRemoteSettings(withInterval(80), newer), isTrue);
    expect(
      await pc.repo.applyRemoteSettings(
        withInterval(40),
        newer.subtract(const Duration(seconds: 1)),
      ),
      isFalse,
    );
    expect(
      (await pc.repo.loadSettings()).activeBreak.interval,
      const Duration(minutes: 80),
    );

    // A change waiting to upload is kept from realtime rows, even newer ones;
    // the sync settles it.
    pc.clock = newer.add(const Duration(minutes: 1));
    await pc.repo.saveSettings(withInterval(90));
    expect(
      await pc.repo.applyRemoteSettings(
        withInterval(30),
        newer.add(const Duration(minutes: 2)),
        unlessPending: true,
      ),
      isFalse,
    );
  });

  test('a local change is uploaded after a short wait', () async {
    final fast = SyncService(
      repo: pc.repo,
      backend: pc.backend,
      debounce: Duration.zero,
      refreshEvery: const Duration(hours: 1),
      retryAfter: const Duration(hours: 1),
    );
    addTearDown(fast.dispose);
    fast.start();
    await fast.sync();
    await pc.repo.saveSettings(withInterval(75));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await fast.sync();
    expect(server.docs[SyncDoc.settings]!.data['activeIntervalSeconds'], 4500);
  });
}
