import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/break_repository.dart';
import 'push_payload.dart';
import 'sync_backend.dart';
import 'sync_codec.dart';

/// Where sync stands, as shown in the settings.
enum SyncPhase {
  /// No account on this device.
  signedOut,

  /// Uploading or downloading.
  syncing,

  /// Up to date with the server.
  synced,

  /// The last attempt failed (no connection, for example); it retries.
  failed,
}

final class SyncStatus {
  const SyncStatus(this.phase, {this.email, this.lastSyncedAt});

  final SyncPhase phase;
  final String? email;
  final DateTime? lastSyncedAt;
}

/// Keeps this device's settings, scheduler state and history in step with
/// the user's other devices (ADR 0007).
///
/// The newest change wins: a value changed here is uploaded unless the
/// server has a newer one, which then replaces it. History events are only
/// added, never replaced. Syncs after every local change, when another device
/// changes something (realtime), every few minutes and when [sync] is called
/// (for example when the app comes to the foreground).
///
/// Settings and countdown, and history, sync in separate lanes, so a slow
/// history download never holds back a change; a settings or countdown row
/// heard by realtime is stored at once, outside both.
class SyncService {
  SyncService({
    required this._repo,
    required this._backend,
    DateTime Function()? now,
    this.pushToken,
    this.pushAccount,
    this.debounce = const Duration(milliseconds: 100),
    this.pullDelay = const Duration(milliseconds: 1500),
    this.refreshEvery = const Duration(minutes: 5),
    this.retryAfter = const Duration(seconds: 30),
  }) : _now = now ?? DateTime.now;

  final BreakRepository _repo;
  final SyncBackend _backend;
  final DateTime Function() _now;

  /// This device's push token, if it can receive push (Android with
  /// Firebase); uploaded so other devices can wake it.
  final Future<String?> Function()? pushToken;
  String? _savedToken;

  bool? _phoneLinked;

  /// Whether the account has a phone or tablet besides this device. Until
  /// the server answers, a signed-in device assumes it does, so time that
  /// may have been spent on the phone is not taken for a break.
  bool get phoneLinked => _email != null && (_phoneLinked ?? true);

  /// Tells the device which account it follows pushes from (`null`: none),
  /// so a signed-out device, or another account, cannot drive it.
  final Future<void> Function(String? userId)? pushAccount;

  /// Wait after a change before uploading, to group quick changes.
  final Duration debounce;

  /// Wait after a change heard by realtime before downloading the history,
  /// to group the rows of one upload; settings and state apply at once.
  final Duration pullDelay;
  final Duration refreshEvery;
  final Duration retryAfter;

  /// Downloaded events overlap the previous download by this much, in case
  /// the server stored some out of order.
  static const _eventsOverlap = Duration(minutes: 2);

  final _remoteChanges = StreamController<void>.broadcast();
  final _statusChanges = StreamController<SyncStatus>.broadcast();

  SyncStatus _status = const SyncStatus(SyncPhase.signedOut);
  String? _email;
  bool _started = false;
  StreamSubscription<String?>? _accountSub;
  void Function()? _stopListening;
  Timer? _debounceTimer;
  Timer? _pullTimer;
  Timer? _refreshTimer;
  Timer? _retryTimer;
  late final _docs = _Lane(() => _guard(_syncDocs));
  late final _events = _Lane(() => _guard(_syncHistory));

  /// The call waking the other devices, while it runs; not awaited by
  /// [sync], so the next change does not wait for it.
  Future<void>? _notifying;

  /// Lanes running, and whether one failed since all were last idle.
  int _active = 0;
  bool _roundFailed = false;

  /// Emits after data from another device was stored here; the app then
  /// reloads its state.
  Stream<void> get remoteChanges => _remoteChanges.stream;

  Stream<SyncStatus> get statusChanges => _statusChanges.stream;
  SyncStatus get status => _status;

  /// Starts syncing if an account is signed in, and follows sign-ins and
  /// sign-outs.
  void start() {
    if (_started) return;
    _started = true;
    _repo.onLocalChange = requestSync;
    _accountSub = _backend.emailChanges.listen(
      _onAccount,
      // A failed token refresh (offline, for example); the client retries
      // on its own and the session stays.
      onError: (Object e) => _log('account: $e'),
    );
    _onAccount(_backend.email, force: true);
  }

  Future<void> sendCode(String email, {String? captchaToken}) =>
      _backend.sendCode(email.trim(), captchaToken: captchaToken);

  /// Signs in. Returns once the code is accepted; the first sync, which
  /// sends this device's history to the account and brings in the account's
  /// settings, countdown and history (newest wins), goes on in the
  /// background ([status] shows it, [whenIdle] waits for it).
  Future<void> verifyCode(String email, String code) async {
    await _backend.verifyCode(email.trim(), code.trim());
    await _signedIn();
  }

  /// Signs in like [verifyCode], to the test account of the stores' review
  /// (ADR 0013).
  Future<void> signInWithPassword(
    String email,
    String password, {
    String? captchaToken,
  }) async {
    await _backend.signInWithPassword(
      email.trim(),
      password,
      captchaToken: captchaToken,
    );
    await _signedIn();
  }

  Future<void> _signedIn() async {
    await _repo.resetSync();
    _onAccount(_backend.email);
  }

  /// Completes when no sync is running or queued, and the other devices
  /// were told about the last upload.
  Future<void> whenIdle() async {
    while (_docs.busy || _events.busy || _notifying != null) {
      await Future.wait([_docs.idle(), _events.idle(), ?_notifying]);
    }
  }

  Future<void> signOut() async {
    // Stop following pushes first: this works offline too.
    await _setPushAccount(null);
    try {
      await _backend.deletePushToken(await _repo.deviceId());
    } catch (e) {
      // Offline: the token stays on the server, but this device already
      // ignores the account's pushes.
      _log('could not remove the push token: $e');
    }
    await _backend.signOut();
    await _repo.setEventsCursor(null);
    _onAccount(null);
  }

  /// Deletes the account and its data on the server, then signs out (FR-20).
  /// This device keeps its own settings, countdown and history. Throws if
  /// the server did not delete it; then nothing changes here.
  Future<void> deleteAccount() async {
    await _backend.deleteAccount();
    await _setPushAccount(null);
    try {
      await _backend.signOut();
    } catch (e) {
      // The account is gone; the client drops the session before calling.
      _log('sign out after deleting the account: $e');
    }
    await _repo.setEventsCursor(null);
    _onAccount(null);
  }

  void _onAccount(String? email, {bool force = false}) {
    if (!force && email == _email) return;
    _email = email;
    // A new account needs this device's token saved again.
    _savedToken = null;
    _phoneLinked = null;
    unawaited(_setPushAccount(email == null ? null : _backend.userId));
    _stopListening?.call();
    _stopListening = null;
    _refreshTimer?.cancel();
    _retryTimer?.cancel();
    if (email == null) {
      _setStatus(const SyncStatus(SyncPhase.signedOut));
      return;
    }
    _stopListening = _backend.listen(
      _onServerChange,
      onReconnect: () {
        // Changes made while realtime was down are not sent again.
        _log('realtime back: catching up');
        sync();
      },
    );
    _refreshTimer = Timer.periodic(refreshEvery, (_) => sync());
    sync();
  }

  /// Syncs soon; quick successive calls lead to one sync.
  void requestSync() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, sync);
  }

  /// The server changed (realtime). A settings or state row is stored at
  /// once, without waiting for any sync; a new history entry is downloaded
  /// shortly after.
  void _onServerChange(SyncDoc? doc, RemoteDoc? row) {
    if (doc == null) {
      _pullTimer?.cancel();
      _pullTimer = Timer(pullDelay, _events.run);
    } else if (row == null) {
      // The row did not come with the change: download it.
      _docs.run();
    } else {
      unawaited(_applyIncoming(doc, row));
    }
  }

  /// Stores [row] unless this device has a change that is pending or not
  /// older (its own upload coming back, for example).
  Future<void> _applyIncoming(SyncDoc doc, RemoteDoc row) async {
    try {
      final applied = switch (doc) {
        SyncDoc.settings => switch (settingsFromJson(row.data)) {
          final s? => await _repo.applyRemoteSettings(
            s,
            row.changedAt,
            unlessPending: true,
          ),
          null => false,
        },
        SyncDoc.schedulerState => await _repo.applyRemoteSchedulerState(
          schedulerStateFromJson(row.data),
          row.changedAt,
          unlessPending: true,
        ),
      };
      if (applied) {
        _log('applied ${doc.name} from another device');
        _remoteChanges.add(null);
      }
    } catch (e) {
      _log('could not apply ${doc.name}: $e');
    }
  }

  static void _log(String message) => debugPrint('Sync: $message');

  /// Uploads local changes and downloads the other devices' ones. Calls made
  /// during a sync lead to one more sync after it; the returned future
  /// completes once that one is done too.
  Future<void> sync() => Future.wait([_docs.run(), _events.run()]);

  /// Runs one lane's [step] with the sync status around it; on failure
  /// everything is retried later.
  Future<void> _guard(Future<void> Function(String device) step) async {
    final email = _backend.email;
    if (email == null) return;
    _retryTimer?.cancel();
    _active++;
    _setStatus(
      SyncStatus(
        SyncPhase.syncing,
        email: email,
        lastSyncedAt: _status.lastSyncedAt,
      ),
    );
    try {
      await step(await _repo.deviceId());
    } catch (e) {
      _log('failed: $e');
      _roundFailed = true;
    } finally {
      _active--;
    }
    if (_active > 0) return;
    if (_backend.email != email) {
      // Signed out meanwhile: this result is about the previous account. A
      // new account has its own sync queued.
      _roundFailed = false;
      return;
    }
    if (_roundFailed) {
      _roundFailed = false;
      _setStatus(
        SyncStatus(
          SyncPhase.failed,
          email: email,
          lastSyncedAt: _status.lastSyncedAt,
        ),
      );
      _retryTimer = Timer(retryAfter, sync);
    } else {
      _setStatus(
        SyncStatus(SyncPhase.synced, email: email, lastSyncedAt: _now()),
      );
    }
  }

  /// The settings and the countdown.
  Future<void> _syncDocs(String device) async {
    final started = DateTime.now();
    // The countdown first: it is what other devices wait for.
    final state = await _syncDoc(
      SyncDoc.schedulerState,
      device: device,
      load: _repo.schedulerStateForSync,
      touch: _repo.saveSchedulerState,
      apply: _repo.applyRemoteSchedulerState,
      markSynced: _repo.markSchedulerStateSynced,
      encode: schedulerStateToJson,
      decode: schedulerStateFromJson,
    );
    final settings = await _syncDoc(
      SyncDoc.settings,
      device: device,
      load: _repo.settingsForSync,
      touch: _repo.saveSettings,
      apply: _repo.applyRemoteSettings,
      markSynced: _repo.markSettingsSynced,
      encode: settingsToJson,
      decode: settingsFromJson,
    );
    if (settings.stored || state.stored) {
      _log(
        'downloaded${state.stored ? ' state' : ''}'
        '${settings.stored ? ' settings' : ''}',
      );
      _remoteChanges.add(null);
    }
    if (settings.uploaded || state.uploaded) {
      _log(
        'uploaded${state.uploaded ? ' state' : ''}'
        '${settings.uploaded ? ' settings' : ''} in '
        '${DateTime.now().difference(started).inMilliseconds} ms',
      );
      final notifying = _notifying = _notify(device);
      unawaited(
        notifying.whenComplete(() {
          if (identical(_notifying, notifying)) _notifying = null;
        }),
      );
    }
  }

  /// The history, then this device's push token and the account's phones.
  Future<void> _syncHistory(String device) async {
    if (await _syncEvents()) _remoteChanges.add(null);
    await _savePushToken(device);
    await _checkPhone(device);
  }

  Future<void> _checkPhone(String device) async {
    final email = _email;
    try {
      final linked = await _backend.hasOtherPushDevice(device);
      // The answer may be for an account signed out meanwhile.
      if (_email == email) _phoneLinked = linked;
    } catch (e) {
      // Keeps the last answer; asked again on the next sync.
      _log('could not check for a phone: $e');
    }
  }

  /// Wakes the other devices so they follow this change with the app closed.
  /// Best effort: without it they catch up when their app runs.
  Future<void> _notify(String device) async {
    try {
      final st = await _repo.schedulerStateForSync();
      if (st == null) return;
      final settings = await _repo.loadSettings();
      await _backend.notifyDevices(
        device,
        pushPayload(settings, st.value, _now(), changedAt: st.changedAt),
      );
    } catch (e) {
      // Push not set up, or no connection: realtime and refresh still work.
      _log('push failed: $e');
    }
  }

  Future<void> _setPushAccount(String? userId) async {
    final set = pushAccount;
    if (set == null) return;
    try {
      await set(userId);
    } catch (e) {
      _log('could not set the push account: $e');
    }
  }

  Future<void> _savePushToken(String device) async {
    final get = pushToken;
    if (get == null) return;
    try {
      final token = await get();
      if (token == null || token == _savedToken) return;
      await _backend.savePushToken(device, token);
      _savedToken = token;
      _log('push token saved');
    } catch (e) {
      // Retried on the next sync.
      _log('could not save the push token: $e');
    }
  }

  /// Syncs one shared document. Returns whether the server's version was
  /// stored here, and whether this device's was uploaded.
  Future<({bool stored, bool uploaded})> _syncDoc<T>(
    SyncDoc doc, {
    required String device,
    required Future<Stamped<T>?> Function() load,
    required Future<void> Function(T) touch,
    required Future<bool> Function(T, DateTime) apply,
    required Future<void> Function(DateTime) markSynced,
    required Map<String, Object?> Function(T) encode,
    required T? Function(Map<String, dynamic>) decode,
  }) async {
    // Stored only if still newer: realtime may have stored a newer one.
    Future<bool> store(RemoteDoc remote) async {
      final value = decode(remote.data);
      if (value == null) return false;
      return apply(value, remote.changedAt);
    }

    const nothing = (stored: false, uploaded: false);
    var local = await load();
    // Changed here: upload right away; the server refuses it only if it has
    // a newer change, which then wins.
    if (local != null &&
        local.pending &&
        local.changedAt.millisecondsSinceEpoch != 0) {
      if (await _backend.push(
        doc,
        encode(local.value),
        local.changedAt,
        device,
      )) {
        await markSynced(local.changedAt);
        return (stored: false, uploaded: true);
      }
      final newer = await _backend.fetch(doc);
      if (newer == null) return nothing;
      return (stored: await store(newer), uploaded: false);
    }
    final remote = await _backend.fetch(doc);
    if (local == null) {
      if (remote == null) return nothing;
      return (stored: await store(remote), uploaded: false);
    }
    if (remote != null &&
        !local.pending &&
        !local.changedAt.isAfter(remote.changedAt)) {
      if (!remote.changedAt.isAfter(local.changedAt)) return nothing;
      return (stored: await store(remote), uploaded: false);
    }
    // Changed here, newer here, or not on the server yet: upload. A value
    // saved before sync existed has no change time; stamp it now.
    if (local.changedAt.millisecondsSinceEpoch == 0) {
      await touch(local.value);
      local = (await load())!;
    }
    if (await _backend.push(
      doc,
      encode(local.value),
      local.changedAt,
      device,
    )) {
      await markSynced(local.changedAt);
      return (stored: false, uploaded: true);
    }
    // The server has a newer change: it wins.
    final newer = await _backend.fetch(doc);
    if (newer == null) return nothing;
    return (stored: await store(newer), uploaded: false);
  }

  /// Uploads new local events and stores the ones from other devices.
  /// Returns whether any was stored here.
  Future<bool> _syncEvents() async {
    final pending = await _repo.unsyncedEvents();
    if (pending.isNotEmpty) {
      await _backend.pushEvents(pending);
      await _repo.markEventsSynced(pending.map((e) => e.id));
    }
    final cursor = await _repo.eventsCursor();
    final remote = await _backend.fetchEvents(cursor?.subtract(_eventsOverlap));
    final added = await _repo.addRemoteEvents(remote.events);
    final newCursor = remote.cursor;
    if (newCursor != null) await _repo.setEventsCursor(newCursor);
    return added > 0;
  }

  void _setStatus(SyncStatus s) {
    _status = s;
    if (!_statusChanges.isClosed) _statusChanges.add(s);
  }

  Future<void> dispose() async {
    _started = false;
    if (_repo.onLocalChange == requestSync) _repo.onLocalChange = null;
    await _accountSub?.cancel();
    _stopListening?.call();
    _debounceTimer?.cancel();
    _pullTimer?.cancel();
    _refreshTimer?.cancel();
    _retryTimer?.cancel();
    await _remoteChanges.close();
    await _statusChanges.close();
  }
}

/// Runs a sync step one at a time. A call made while it runs leads to one
/// more run after it, shared by all such calls, and waits for that run.
final class _Lane {
  _Lane(this._step);

  /// Must not throw.
  final Future<void> Function() _step;
  Future<void>? _running;
  Future<void>? _next;

  bool get busy => _running != null;

  Future<void> run() {
    final running = _running;
    if (running == null) {
      return _running = _step().whenComplete(() => _running = null);
    }
    return _next ??= running.then((_) {
      _next = null;
      return run();
    });
  }

  /// Completes when the current run, and the one queued after it, are done.
  Future<void> idle() async => await (_next ?? _running);
}
