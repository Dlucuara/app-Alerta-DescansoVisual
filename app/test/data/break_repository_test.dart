import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/data/break_repository.dart';
import 'package:descansovisual/data/database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late BreakRepository repo;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = BreakRepository(db);
  });

  tearDown(() => db.close());

  group('settings', () {
    test('defaults when nothing was saved', () async {
      expect(await repo.loadSettings(), const BreakSettings());
    });

    test('round trip and overwrite keep a single row', () async {
      const base = BreakSettings();
      final custom = base.copyWith(
        activeBreak: base.activeBreak.copyWith(
          interval: const Duration(minutes: 45),
          duration: const Duration(minutes: 3),
        ),
        microBreak: base.microBreak.copyWith(enabled: true),
        activeHours: const ActiveHours(
          start: DayTime(22, 30),
          end: DayTime(6, 15),
        ),
        snoozeDuration: const Duration(minutes: 10),
        maxConsecutiveSnoozes: 1,
        microSkipMargin: const Duration(minutes: 2),
      );
      await repo.saveSettings(base);
      await repo.saveSettings(custom);

      expect(await repo.loadSettings(), custom);
      expect(await db.select(db.settingsTable).get(), hasLength(1));
    });

    test('rejects invalid settings', () async {
      const base = BreakSettings();
      final invalid = base.copyWith(
        activeBreak: base.activeBreak.copyWith(
          interval: const Duration(minutes: 5),
        ),
      );
      expect(() => repo.saveSettings(invalid), throwsArgumentError);
    });

    test('watchSettings emits defaults, then saved values', () async {
      final custom = const BreakSettings().copyWith(maxConsecutiveSnoozes: 0);
      final expectation = expectLater(
        repo.watchSettings(),
        emitsInOrder([const BreakSettings(), custom]),
      );
      await pumpEventQueue();
      await repo.saveSettings(custom);
      await expectation;
    });
  });

  test('single-row tables reject any id other than 1', () async {
    await expectLater(
      db.customStatement(
        'INSERT INTO scheduler_state (id, consecutive_snoozes, '
        'paused_indefinitely) VALUES (2, 0, 0)',
      ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('upgrades a schema 1 database to the latest schema', () async {
    final old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE settings (
              id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1),
              active_enabled INTEGER NOT NULL,
              active_interval_seconds INTEGER NOT NULL,
              active_duration_seconds INTEGER NOT NULL,
              micro_enabled INTEGER NOT NULL,
              micro_interval_seconds INTEGER NOT NULL,
              micro_duration_seconds INTEGER NOT NULL,
              active_hours_start_minutes INTEGER NOT NULL,
              active_hours_end_minutes INTEGER NOT NULL,
              snooze_seconds INTEGER NOT NULL,
              max_consecutive_snoozes INTEGER NOT NULL,
              micro_skip_margin_seconds INTEGER NOT NULL
            )''');
          raw.execute('''
            INSERT INTO settings VALUES
              (1, 1, 2700, 300, 0, 1200, 20, 540, 1020, 300, 2, 300)''');
          raw.execute('''
            CREATE TABLE scheduler_state (
              id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1),
              last_active_break_at INTEGER NULL,
              last_micro_break_at INTEGER NULL,
              snooze_kind TEXT NULL,
              snooze_until INTEGER NULL,
              consecutive_snoozes INTEGER NOT NULL,
              paused_until INTEGER NULL,
              paused_indefinitely INTEGER NOT NULL
            )''');
          raw.execute('''
            INSERT INTO scheduler_state VALUES
              (1, 1796634000, NULL, NULL, NULL, 0, NULL, 0)''');
          raw.execute('''
            CREATE TABLE break_events (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              kind TEXT NOT NULL,
              outcome TEXT NOT NULL,
              at INTEGER NOT NULL
            )''');
          raw.execute(
            "INSERT INTO break_events (kind, outcome, at) "
            "VALUES ('active', 'completed', 1796634000)",
          );
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(old.close);

    final settings = await BreakRepository(old).loadSettings();
    expect(settings.activeBreak.interval, const Duration(minutes: 45));
    expect(settings.activeHours.start, const DayTime(9, 0));
    expect(settings.activeHours.enabled, isFalse);
    expect(await BreakRepository(old).loadAppearance(), const Appearance());
    final st = await BreakRepository(old).loadSchedulerState();
    expect(st.lastActiveBreakAt, isNotNull);
    expect(st.pausedAt, isNull);
    // Migrated timers wait for "Start".
    expect(st.running, isFalse);
    expect(await BreakRepository(old).loadStartWithSystem(), isTrue);
    // Schema 8: existing rows are ready for their first sync.
    final events = await BreakRepository(old).unsyncedEvents();
    expect(events, hasLength(1));
    expect(events.single.id, hasLength(32));
    final stamped = await BreakRepository(old).settingsForSync();
    expect(stamped?.changedAt.millisecondsSinceEpoch, 0);
    expect(stamped?.pending, isFalse);
  });

  test('migrates the appearance from schema 5, keeping the choices', () async {
    final old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE appearance (
              id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1),
              dark_mode INTEGER NOT NULL,
              accent TEXT NOT NULL
            )''');
          raw.execute("INSERT INTO appearance VALUES (1, 1, 'red')");
          raw.execute('''
            CREATE TABLE scheduler_state (
              id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1),
              last_active_break_at INTEGER NULL,
              last_micro_break_at INTEGER NULL,
              snooze_kind TEXT NULL,
              snooze_until INTEGER NULL,
              consecutive_snoozes INTEGER NOT NULL,
              paused_at INTEGER NULL,
              paused_until INTEGER NULL,
              paused_indefinitely INTEGER NOT NULL
            )''');
          raw.execute('''
            INSERT INTO scheduler_state VALUES
              (1, 1796634000, NULL, NULL, NULL, 0, NULL, NULL, 0)''');
          raw.execute('''
            CREATE TABLE settings (
              id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1),
              active_enabled INTEGER NOT NULL,
              active_interval_seconds INTEGER NOT NULL,
              active_duration_seconds INTEGER NOT NULL,
              micro_enabled INTEGER NOT NULL,
              micro_interval_seconds INTEGER NOT NULL,
              micro_duration_seconds INTEGER NOT NULL,
              active_hours_start_minutes INTEGER NOT NULL,
              active_hours_end_minutes INTEGER NOT NULL,
              active_hours_enabled INTEGER NOT NULL DEFAULT 0,
              snooze_seconds INTEGER NOT NULL,
              max_consecutive_snoozes INTEGER NOT NULL,
              micro_skip_margin_seconds INTEGER NOT NULL
            )''');
          raw.execute('''
            CREATE TABLE break_events (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              kind TEXT NOT NULL,
              outcome TEXT NOT NULL,
              at INTEGER NOT NULL
            )''');
          raw.execute(
            "INSERT INTO break_events (kind, outcome, at) "
            "VALUES ('active', 'completed', 1796634000)",
          );
          raw.execute('''
            CREATE TABLE desktop_settings (
              id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1),
              start_with_system INTEGER NOT NULL
            )''');
          raw.execute('INSERT INTO desktop_settings VALUES (1, 0)');
          raw.execute('PRAGMA user_version = 5');
        },
      ),
    );
    addTearDown(old.close);

    expect(
      await BreakRepository(old).loadAppearance(),
      // The old dark mode switch becomes the "dark" choice.
      const Appearance(theme: ThemeChoice.dark, accent: AccentColor.red),
    );
    final st = await BreakRepository(old).loadSchedulerState();
    expect(st.lastActiveBreakAt, isNotNull);
    expect(st.running, isFalse);
    expect(await BreakRepository(old).loadStartWithSystem(), isFalse);
    expect(await BreakRepository(old).watchWaitWhileBusy().first, isTrue);
    expect(await BreakRepository(old).watchFullScreenBreak().first, isTrue);
    expect(await BreakRepository(old).loadBlinksShown(), isEmpty);
  });

  test('wait while busy defaults to true and keeps the other choice', () async {
    expect(await repo.watchWaitWhileBusy().first, isTrue);
    await repo.saveStartWithSystem(false);
    await repo.saveWaitWhileBusy(false);
    expect(await repo.watchWaitWhileBusy().first, isFalse);
    expect(await repo.loadStartWithSystem(), isFalse);
    await repo.saveStartWithSystem(true);
    expect(await repo.watchWaitWhileBusy().first, isFalse);
  });

  test('full-screen breaks default to true, kept with the others', () async {
    expect(await repo.watchFullScreenBreak().first, isTrue);
    await repo.saveWaitWhileBusy(false);
    await repo.saveFullScreenBreak(false);
    expect(await repo.watchFullScreenBreak().first, isFalse);
    expect(await repo.watchWaitWhileBusy().first, isFalse);
    await repo.saveWaitWhileBusy(true);
    expect(await repo.watchFullScreenBreak().first, isFalse);
  });

  test('remembers when guided blinking was shown, with the others', () async {
    expect(await repo.loadBlinksShown(), isEmpty);
    final shown = [DateTime(2026, 12, 7, 9), DateTime(2026, 12, 7, 13)];
    await repo.saveWaitWhileBusy(false);
    await repo.saveBlinksShown(shown);
    expect(await repo.loadBlinksShown(), shown);
    expect(await repo.watchWaitWhileBusy().first, isFalse);
    const off = BreakSettings(guidedBlink: false, blinkCues: false);
    await repo.saveSettings(off);
    expect(await repo.loadSettings(), off);
  });

  test('keeps that the timer stopped by itself', () async {
    const st = SchedulerState(running: false, stoppedByInactivity: true);
    await repo.saveSchedulerState(st);
    expect(await repo.loadSchedulerState(), st);
  });

  test('start with system defaults to true and round trips', () async {
    expect(await repo.loadStartWithSystem(), isTrue);
    final expectation = expectLater(
      repo.watchStartWithSystem(),
      emitsInOrder([true, false]),
    );
    await pumpEventQueue();
    await repo.saveStartWithSystem(false);
    await expectation;
    expect(await repo.loadStartWithSystem(), isFalse);
  });

  group('appearance', () {
    test('defaults to the system theme and teal', () async {
      expect(await repo.loadAppearance(), const Appearance());
    });

    test('round trip and watch', () async {
      const look = Appearance(
        language: AppLanguage.de,
        theme: ThemeChoice.light,
        accent: AccentColor.amber,
        timerStyle: TimerStyle.retro,
      );
      final expectation = expectLater(
        repo.watchAppearance(),
        emitsInOrder([const Appearance(), look]),
      );
      await pumpEventQueue();
      await repo.saveAppearance(look);
      await expectation;
      expect(await repo.loadAppearance(), look);
    });
  });

  group('scheduler state', () {
    test('stopped on first launch', () async {
      expect(
        await repo.loadSchedulerState(),
        const SchedulerState(running: false),
      );
    });

    test('round trip, including snooze and pause, then clearing', () async {
      final state = SchedulerState(
        lastActiveBreakAt: DateTime(2026, 12, 7, 9, 5),
        lastMicroBreakAt: DateTime(2026, 12, 7, 9, 25),
        snooze: (kind: BreakKind.micro, until: DateTime(2026, 12, 7, 9, 50)),
        consecutiveSnoozes: 1,
        pausedAt: DateTime(2026, 12, 7, 7),
        pausedUntil: DateTime(2026, 12, 7, 8),
        pausedIndefinitely: true,
        running: false,
        ongoingBreak: (
          kind: BreakKind.micro,
          startedAt: DateTime(2026, 12, 7, 9, 30),
          duration: const Duration(seconds: 20),
        ),
      );
      await repo.saveSchedulerState(state);
      expect(await repo.loadSchedulerState(), state);

      await repo.saveSchedulerState(const SchedulerState());
      expect(await repo.loadSchedulerState(), const SchedulerState());
      expect(await db.select(db.schedulerStateTable).get(), hasLength(1));
    });
  });

  group('history (RF-09)', () {
    BreakEvent event(BreakOutcome outcome, DateTime at) =>
        BreakEvent(kind: BreakKind.active, outcome: outcome, at: at);

    test('returns only the events of the given day, oldest first', () async {
      final late = event(BreakOutcome.skipped, DateTime(2026, 12, 7, 21));
      final early = event(BreakOutcome.completed, DateTime(2026, 12, 7, 9));
      await repo.addEvent(
        event(BreakOutcome.completed, DateTime(2026, 12, 6, 23, 59)),
      );
      await repo.addEvent(late);
      await repo.addEvent(early);
      await repo.addEvent(event(BreakOutcome.snoozed, DateTime(2026, 12, 8)));

      expect(await repo.eventsOn(DateTime(2026, 12, 7, 15)), [early, late]);
    });

    test('watchEventsOn emits when an event is added', () async {
      final day = DateTime(2026, 12, 7);
      final e = event(BreakOutcome.interrupted, DateTime(2026, 12, 7, 10));
      final expectation = expectLater(
        repo.watchEventsOn(day),
        emitsInOrder([
          isEmpty,
          [e],
        ]),
      );
      await pumpEventQueue();
      await repo.addEvent(e);
      await expectation;
    });
  });

  group('sync (ADR 0007)', () {
    late DateTime now;
    late BreakRepository stamped;
    var localChanges = 0;

    setUp(() {
      now = DateTime(2026, 12, 11, 9);
      localChanges = 0;
      stamped = BreakRepository(db, now: () => now)
        ..onLocalChange = () => localChanges++;
    });

    test('local saves are stamped and pending', () async {
      expect(await stamped.settingsForSync(), isNull);
      await stamped.saveSettings(const BreakSettings());
      await stamped.saveSchedulerState(const SchedulerState());
      final s = await stamped.settingsForSync();
      expect(s!.changedAt, now);
      expect(s.pending, isTrue);
      expect((await stamped.schedulerStateForSync())!.pending, isTrue);
      expect(localChanges, 2);
    });

    test('marking synced keeps a change made after the upload', () async {
      await stamped.saveSettings(const BreakSettings());
      final uploaded = now;
      now = now.add(const Duration(seconds: 3));
      await stamped.saveSettings(const BreakSettings());
      await stamped.markSettingsSynced(uploaded);
      expect((await stamped.settingsForSync())!.pending, isTrue);
      await stamped.markSettingsSynced(now);
      expect((await stamped.settingsForSync())!.pending, isFalse);
    });

    test(
      'remote values are stored as synced, without a local change',
      () async {
        final at = DateTime(2026, 12, 11, 8);
        await stamped.applyRemoteSchedulerState(
          SchedulerState(lastActiveBreakAt: at),
          at,
        );
        final st = await stamped.schedulerStateForSync();
        expect(st!.value.lastActiveBreakAt, at);
        expect(st.changedAt, at);
        expect(st.pending, isFalse);
        expect(localChanges, 0);
      },
    );

    test('remote values the app could not have saved are ignored', () async {
      final at = now;
      final future = now.add(const Duration(days: 2));
      final state = SchedulerState(lastActiveBreakAt: at);
      Future<bool> apply(SchedulerState s, DateTime changedAt) =>
          stamped.applyRemoteSchedulerState(s, changedAt);

      // A change dated in the future would win over every later one.
      expect(await apply(state, future), isFalse);
      expect(
        await stamped.applyRemoteSettings(const BreakSettings(), future),
        isFalse,
      );
      expect(await apply(SchedulerState(pausedUntil: future), at), isFalse);
      expect(await stamped.schedulerStateForSync(), isNull);
      expect(await stamped.settingsForSync(), isNull);

      expect(await apply(state, at), isTrue);
    });

    test('remote events skip known ids and breaks alike', () async {
      final at = DateTime(2026, 12, 11, 10);
      await stamped.addEvent(
        BreakEvent(
          kind: BreakKind.active,
          outcome: BreakOutcome.completed,
          at: at,
        ),
      );
      final mine = (await stamped.unsyncedEvents()).single;
      final added = await stamped.addRemoteEvents([
        mine,
        (
          id: 'b' * 32,
          event: BreakEvent(
            kind: BreakKind.active,
            outcome: BreakOutcome.completed,
            at: at.add(const Duration(seconds: 30)),
          ),
        ),
        (
          id: 'c' * 32,
          event: BreakEvent(
            kind: BreakKind.active,
            outcome: BreakOutcome.skipped,
            at: at.add(const Duration(hours: 1)),
          ),
        ),
      ]);
      expect(added, 1);
      expect(await stamped.eventsOn(at), hasLength(2));
      // Downloaded events are not uploaded again.
      expect((await stamped.unsyncedEvents()).map((e) => e.id), [mine.id]);
      await stamped.markEventsSynced([mine.id]);
      expect(await stamped.unsyncedEvents(), isEmpty);
      await stamped.resetSync();
      expect(await stamped.unsyncedEvents(), hasLength(2));
    });

    test('device id is created once, even when asked for at once', () async {
      final ids = await Future.wait([
        stamped.deviceId(),
        stamped.setEventsCursor(null).then((_) => stamped.deviceId()),
        stamped.deviceId(),
      ]);
      expect(ids.toSet(), hasLength(1));
    });

    test('device id and events cursor persist', () async {
      final id = await stamped.deviceId();
      expect(await stamped.deviceId(), id);
      expect(await stamped.eventsCursor(), isNull);
      await stamped.setEventsCursor(now);
      expect(await stamped.eventsCursor(), now);
      await stamped.setEventsCursor(null);
      expect(await stamped.eventsCursor(), isNull);
    });
  });
}
