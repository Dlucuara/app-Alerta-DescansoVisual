import 'dart:async';

import '../data/break_repository.dart';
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
class SyncService {
  SyncService({
    required this._repo,
    required this._backend,
    DateTime Function()? now,
    this.debounce = const Duration(seconds: 1),
    this.refreshEvery = const Duration(minutes: 5),
    this.retryAfter = const Duration(seconds: 30),
  }) : _now = now ?? DateTime.now;

  final BreakRepository _repo;
  final SyncBackend _backend;
  final DateTime Function() _now;

  /// Wait after a change before uploading, to group quick changes.
  final Duration debounce;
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
  Timer? _refreshTimer;
  Timer? _retryTimer;
  Future<void>? _running;
  bool _again = false;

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
    _accountSub = _backend.emailChanges.listen(_onAccount);
    _onAccount(_backend.email, force: true);
  }

  Future<void> sendCode(String email) => _backend.sendCode(email.trim());

  /// Signs in. Returns once the code is accepted; the first sync, which
  /// sends this device's history to the account and brings in the account's
  /// settings, countdown and history (newest wins), goes on in the
  /// background ([status] shows it, [whenIdle] waits for it).
  Future<void> verifyCode(String email, String code) async {
    await _backend.verifyCode(email.trim(), code.trim());
    await _repo.resetSync();
    _onAccount(_backend.email);
  }

  /// Completes when no sync is running or queued.
  Future<void> whenIdle() async {
    for (var r = _running; r != null; r = _running) {
      await r;
    }
  }

  Future<void> signOut() async {
    await _backend.signOut();
    await _repo.setEventsCursor(null);
    _onAccount(null);
  }

  void _onAccount(String? email, {bool force = false}) {
    if (!force && email == _email) return;
    _email = email;
    _stopListening?.call();
    _stopListening = null;
    _refreshTimer?.cancel();
    _retryTimer?.cancel();
    if (email == null) {
      _setStatus(const SyncStatus(SyncPhase.signedOut));
      return;
    }
    _stopListening = _backend.listen(requestSync);
    _refreshTimer = Timer.periodic(refreshEvery, (_) => sync());
    sync();
  }

  /// Syncs soon; quick successive calls lead to one sync.
  void requestSync() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, sync);
  }

  /// Uploads local changes and downloads the other devices' ones. Calls made
  /// during a sync lead to one more sync after it.
  Future<void> sync() {
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    return _running = _sync().whenComplete(() {
      _running = null;
      if (_again) {
        _again = false;
        sync();
      }
    });
  }

  Future<void> _sync() async {
    final email = _backend.email;
    if (email == null) return;
    _retryTimer?.cancel();
    _setStatus(
      SyncStatus(
        SyncPhase.syncing,
        email: email,
        lastSyncedAt: _status.lastSyncedAt,
      ),
    );
    try {
      final device = await _repo.deviceId();
      final settingsChanged = await _syncDoc(
        SyncDoc.settings,
        device: device,
        load: _repo.settingsForSync,
        touch: _repo.saveSettings,
        apply: _repo.applyRemoteSettings,
        markSynced: _repo.markSettingsSynced,
        encode: settingsToJson,
        decode: settingsFromJson,
      );
      final stateChanged = await _syncDoc(
        SyncDoc.schedulerState,
        device: device,
        load: _repo.schedulerStateForSync,
        touch: _repo.saveSchedulerState,
        apply: _repo.applyRemoteSchedulerState,
        markSynced: _repo.markSchedulerStateSynced,
        encode: schedulerStateToJson,
        decode: schedulerStateFromJson,
      );
      final eventsChanged = await _syncEvents();
      _setStatus(
        SyncStatus(SyncPhase.synced, email: email, lastSyncedAt: _now()),
      );
      if (settingsChanged || stateChanged || eventsChanged) {
        _remoteChanges.add(null);
      }
    } catch (_) {
      _setStatus(
        SyncStatus(
          SyncPhase.failed,
          email: email,
          lastSyncedAt: _status.lastSyncedAt,
        ),
      );
      _retryTimer = Timer(retryAfter, sync);
    }
  }

  /// Syncs one shared document. Returns whether the server's version was
  /// stored here.
  Future<bool> _syncDoc<T>(
    SyncDoc doc, {
    required String device,
    required Future<Stamped<T>?> Function() load,
    required Future<void> Function(T) touch,
    required Future<void> Function(T, DateTime) apply,
    required Future<void> Function(DateTime) markSynced,
    required Map<String, Object?> Function(T) encode,
    required T? Function(Map<String, dynamic>) decode,
  }) async {
    Future<bool> store(RemoteDoc remote) async {
      final value = decode(remote.data);
      if (value == null) return false;
      await apply(value, remote.changedAt);
      return true;
    }

    var local = await load();
    final remote = await _backend.fetch(doc);
    if (local == null) return remote != null && await store(remote);
    if (remote != null &&
        !local.pending &&
        !local.changedAt.isAfter(remote.changedAt)) {
      return remote.changedAt.isAfter(local.changedAt) && await store(remote);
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
      return false;
    }
    // The server has a newer change: it wins.
    final newer = await _backend.fetch(doc);
    return newer != null && await store(newer);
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
    _refreshTimer?.cancel();
    _retryTimer?.cancel();
    await _remoteChanges.close();
    await _statusChanges.close();
  }
}
