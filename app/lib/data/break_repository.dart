import 'dart:math';

import 'package:drift/drift.dart';

import '../core/core.dart';
import 'database.dart';

/// A value as stored on this device, with when it last changed here and
/// whether that change still has to be uploaded (ADR 0007).
typedef Stamped<T> = ({T value, DateTime changedAt, bool pending});

/// A history event with the id it has on every device.
typedef SyncedEvent = ({String id, BreakEvent event});

/// A new random id for an event (128 bits, hex).
String newSyncId() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// Reads and writes settings, scheduler state and history.
class BreakRepository {
  BreakRepository(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  static const _rowId = 1;

  /// Called after the user changes settings, scheduler state or history on
  /// this device (not after [applyRemoteSettings] and the like), so sync can
  /// upload it.
  void Function()? onLocalChange;

  // Settings

  /// The saved settings, or the defaults if nothing was saved yet.
  Future<BreakSettings> loadSettings() async {
    final row = await _settingsQuery().getSingleOrNull();
    return row == null ? const BreakSettings() : _settingsFromRow(row);
  }

  Stream<BreakSettings> watchSettings() =>
      _settingsQuery().watchSingleOrNull().map(
        (row) => row == null ? const BreakSettings() : _settingsFromRow(row),
      );

  Future<void> saveSettings(BreakSettings s) async {
    await _writeSettings(s, _now(), pending: true);
    onLocalChange?.call();
  }

  Future<void> _writeSettings(
    BreakSettings s,
    DateTime changedAt, {
    required bool pending,
  }) {
    if (!s.isValid) throw ArgumentError.value(s, 's', 'Invalid settings');
    return _db
        .into(_db.settingsTable)
        .insertOnConflictUpdate(
          SettingsTableCompanion.insert(
            id: const Value(_rowId),
            activeEnabled: s.activeBreak.enabled,
            activeIntervalSeconds: s.activeBreak.interval.inSeconds,
            activeDurationSeconds: s.activeBreak.duration.inSeconds,
            microEnabled: s.microBreak.enabled,
            microIntervalSeconds: s.microBreak.interval.inSeconds,
            microDurationSeconds: s.microBreak.duration.inSeconds,
            activeHoursStartMinutes: s.activeHours.start.minutesSinceMidnight,
            activeHoursEndMinutes: s.activeHours.end.minutesSinceMidnight,
            activeHoursEnabled: Value(s.activeHours.enabled),
            snoozeSeconds: s.snoozeDuration.inSeconds,
            maxConsecutiveSnoozes: s.maxConsecutiveSnoozes,
            microSkipMarginSeconds: s.microSkipMargin.inSeconds,
            guidedBlink: Value(s.guidedBlink),
            blinkCues: Value(s.blinkCues),
            changedAtMs: Value(changedAt.millisecondsSinceEpoch),
            pendingSync: Value(pending),
          ),
        );
  }

  // Scheduler state

  /// The saved scheduler state, or an empty state on first launch.
  Future<SchedulerState> loadSchedulerState() async {
    final row = await (_db.select(
      _db.schedulerStateTable,
    )..where((t) => t.id.equals(_rowId))).getSingleOrNull();
    // First launch: the timer waits for "Start".
    return row == null
        ? const SchedulerState(running: false)
        : _stateFromRow(row);
  }

  Future<void> saveSchedulerState(SchedulerState s) async {
    await _writeSchedulerState(s, _now(), pending: true);
    onLocalChange?.call();
  }

  Future<void> _writeSchedulerState(
    SchedulerState s,
    DateTime changedAt, {
    required bool pending,
  }) {
    final snooze = s.snooze;
    return _db
        .into(_db.schedulerStateTable)
        .insertOnConflictUpdate(
          SchedulerStateTableCompanion.insert(
            id: const Value(_rowId),
            lastActiveBreakAt: Value(s.lastActiveBreakAt),
            lastMicroBreakAt: Value(s.lastMicroBreakAt),
            snoozeKind: Value(snooze?.kind),
            snoozeUntil: Value(snooze?.until),
            consecutiveSnoozes: s.consecutiveSnoozes,
            pausedAt: Value(s.pausedAt),
            pausedUntil: Value(s.pausedUntil),
            pausedIndefinitely: s.pausedIndefinitely,
            running: Value(s.running),
            stoppedByInactivity: Value(s.stoppedByInactivity),
            ongoingKind: Value(s.ongoingBreak?.kind),
            ongoingStartedAt: Value(s.ongoingBreak?.startedAt),
            ongoingDurationSeconds: Value(s.ongoingBreak?.duration.inSeconds),
            changedAtMs: Value(changedAt.millisecondsSinceEpoch),
            pendingSync: Value(pending),
          ),
        );
  }

  // Appearance

  /// The saved look of the app, or the defaults (light, teal).
  Stream<Appearance> watchAppearance() =>
      _appearanceQuery().watchSingleOrNull().map(_appearanceFromRow);

  Future<Appearance> loadAppearance() async =>
      _appearanceFromRow(await _appearanceQuery().getSingleOrNull());

  Future<void> saveAppearance(Appearance a) {
    return _db
        .into(_db.appearanceTable)
        .insertOnConflictUpdate(
          AppearanceTableCompanion.insert(
            id: const Value(_rowId),
            darkMode: a.theme == ThemeChoice.dark,
            accent: a.accent,
            timerStyle: Value(a.timerStyle),
            themeChoice: Value(a.theme),
            language: Value(a.language),
          ),
        );
  }

  SimpleSelectStatement<$AppearanceTableTable, AppearanceRow>
  _appearanceQuery() =>
      _db.select(_db.appearanceTable)..where((t) => t.id.equals(_rowId));

  static Appearance _appearanceFromRow(AppearanceRow? r) => r == null
      ? const Appearance()
      : Appearance(
          theme: r.themeChoice,
          accent: r.accent,
          timerStyle: r.timerStyle,
          language: r.language,
        );

  // Desktop

  /// Whether the app starts with the operating system (Windows). Defaults to
  /// true when nothing was saved.
  Stream<bool> watchStartWithSystem() => _desktopQuery()
      .watchSingleOrNull()
      .map((r) => r?.startWithSystem ?? true);

  Future<bool> loadStartWithSystem() async =>
      (await _desktopQuery().getSingleOrNull())?.startWithSystem ?? true;

  Future<void> saveStartWithSystem(bool value) {
    return _db
        .into(_db.desktopSettingsTable)
        .insertOnConflictUpdate(
          DesktopSettingsTableCompanion.insert(
            id: const Value(_rowId),
            startWithSystem: value,
          ),
        );
  }

  /// Whether breaks wait on this device while the user is busy. Defaults to
  /// true when nothing was saved.
  Stream<bool> watchWaitWhileBusy() =>
      _desktopQuery().watchSingleOrNull().map((r) => r?.waitWhileBusy ?? true);

  Future<void> saveWaitWhileBusy(bool value) => _db.transaction(() async {
    await _db
        .into(_db.desktopSettingsTable)
        .insertOnConflictUpdate(
          DesktopSettingsTableCompanion.insert(
            id: const Value(_rowId),
            startWithSystem: await loadStartWithSystem(),
            waitWhileBusy: Value(value),
          ),
        );
  });

  /// Whether breaks fill the screen on this device (Windows). Defaults to
  /// true when nothing was saved.
  Stream<bool> watchFullScreenBreak() => _desktopQuery()
      .watchSingleOrNull()
      .map((r) => r?.fullScreenBreak ?? true);

  Future<void> saveFullScreenBreak(bool value) => _db.transaction(() async {
    await _db
        .into(_db.desktopSettingsTable)
        .insertOnConflictUpdate(
          DesktopSettingsTableCompanion.insert(
            id: const Value(_rowId),
            startWithSystem: await loadStartWithSystem(),
            fullScreenBreak: Value(value),
          ),
        );
  });

  /// When guided blinking was last shown on this device (FR-19).
  Future<List<DateTime>> loadBlinksShown() async => BlinkGuide.decode(
    (await _desktopQuery().getSingleOrNull())?.blinksShown ?? '',
  );

  Future<void> saveBlinksShown(List<DateTime> shown) =>
      _db.transaction(() async {
        await _db
            .into(_db.desktopSettingsTable)
            .insertOnConflictUpdate(
              DesktopSettingsTableCompanion.insert(
                id: const Value(_rowId),
                startWithSystem: await loadStartWithSystem(),
                blinksShown: Value(BlinkGuide.encode(shown)),
              ),
            );
      });

  SimpleSelectStatement<$DesktopSettingsTableTable, DesktopSettingsRow>
  _desktopQuery() =>
      _db.select(_db.desktopSettingsTable)..where((t) => t.id.equals(_rowId));

  // History

  Future<void> addEvent(BreakEvent e) async {
    await _db
        .into(_db.breakEvents)
        .insert(
          BreakEventsCompanion.insert(
            kind: e.kind,
            outcome: e.outcome,
            at: e.at,
            syncId: Value(newSyncId()),
          ),
        );
    onLocalChange?.call();
  }

  /// Events of the local calendar day of [day], oldest first.
  Future<List<BreakEvent>> eventsOn(DateTime day) => _eventsOnQuery(day).get();

  Stream<List<BreakEvent>> watchEventsOn(DateTime day) =>
      _eventsOnQuery(day).watch();

  /// Events from [start] until just before [end], oldest first.
  Stream<List<BreakEvent>> watchEventsBetween(DateTime start, DateTime end) =>
      _eventsBetweenQuery(start, end).watch();

  Selectable<BreakEvent> _eventsOnQuery(DateTime day) => _eventsBetweenQuery(
    DateTime(day.year, day.month, day.day),
    DateTime(day.year, day.month, day.day + 1),
  );

  Selectable<BreakEvent> _eventsBetweenQuery(DateTime start, DateTime end) {
    final query = _db.select(_db.breakEvents)
      ..where(
        (t) => t.at.isBiggerOrEqualValue(start) & t.at.isSmallerThanValue(end),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.at), (t) => OrderingTerm.asc(t.id)]);
    return query.map(
      (r) => BreakEvent(kind: r.kind, outcome: r.outcome, at: r.at),
    );
  }

  // Sync (ADR 0007)

  /// The stored settings for sync, or `null` if they were never saved.
  Future<Stamped<BreakSettings>?> settingsForSync() async {
    final row = await _settingsQuery().getSingleOrNull();
    if (row == null) return null;
    return (
      value: _settingsFromRow(row),
      changedAt: DateTime.fromMillisecondsSinceEpoch(row.changedAtMs),
      pending: row.pendingSync,
    );
  }

  bool _isFuture(DateTime changedAt) =>
      changedAt.isAfter(_now().add(SchedulerState.maxAhead));

  /// Stores settings that came from another device, unless the stored ones
  /// changed at or after [changedAt] (or, with [unlessPending], are waiting
  /// to upload). Returns whether they were stored. The check and the write
  /// are one step, so a newer value stored meanwhile is never overwritten.
  ///
  /// A [changedAt] far in the future is ignored: as the newest change wins,
  /// it would block every later one.
  Future<bool> applyRemoteSettings(
    BreakSettings s,
    DateTime changedAt, {
    bool unlessPending = false,
  }) => _db.transaction(() async {
    if (_isFuture(changedAt)) return false;
    final row = await _settingsQuery().getSingleOrNull();
    if (row != null &&
        (row.changedAtMs >= changedAt.millisecondsSinceEpoch ||
            (unlessPending && row.pendingSync))) {
      return false;
    }
    await _writeSettings(s, changedAt, pending: false);
    return true;
  });

  /// Marks the settings as uploaded, unless they changed again since
  /// [changedAt].
  Future<void> markSettingsSynced(DateTime changedAt) =>
      (_db.update(_db.settingsTable)..where(
            (t) =>
                t.id.equals(_rowId) &
                t.changedAtMs.equals(changedAt.millisecondsSinceEpoch),
          ))
          .write(const SettingsTableCompanion(pendingSync: Value(false)));

  /// The stored scheduler state for sync, or `null` on first launch.
  Future<Stamped<SchedulerState>?> schedulerStateForSync() async {
    final row = await (_db.select(
      _db.schedulerStateTable,
    )..where((t) => t.id.equals(_rowId))).getSingleOrNull();
    if (row == null) return null;
    return (
      value: _stateFromRow(row),
      changedAt: DateTime.fromMillisecondsSinceEpoch(row.changedAtMs),
      pending: row.pendingSync,
    );
  }

  /// Stores scheduler state that came from another device, on the same
  /// terms as [applyRemoteSettings]. State the app could not have saved is
  /// ignored too.
  Future<bool> applyRemoteSchedulerState(
    SchedulerState s,
    DateTime changedAt, {
    bool unlessPending = false,
  }) => _db.transaction(() async {
    if (_isFuture(changedAt) || !s.isValidAt(changedAt)) return false;
    final row = await (_db.select(
      _db.schedulerStateTable,
    )..where((t) => t.id.equals(_rowId))).getSingleOrNull();
    if (row != null &&
        (row.changedAtMs >= changedAt.millisecondsSinceEpoch ||
            (unlessPending && row.pendingSync))) {
      return false;
    }
    await _writeSchedulerState(s, changedAt, pending: false);
    return true;
  });

  /// Marks the scheduler state as uploaded, unless it changed again since
  /// [changedAt].
  Future<void> markSchedulerStateSynced(DateTime changedAt) =>
      (_db.update(_db.schedulerStateTable)..where(
            (t) =>
                t.id.equals(_rowId) &
                t.changedAtMs.equals(changedAt.millisecondsSinceEpoch),
          ))
          .write(const SchedulerStateTableCompanion(pendingSync: Value(false)));

  /// History events not uploaded yet, oldest first.
  Future<List<SyncedEvent>> unsyncedEvents() async {
    final rows =
        await (_db.select(_db.breakEvents)
              ..where((t) => t.synced.equals(false) & t.syncId.isNotNull())
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return [
      for (final r in rows)
        (
          id: r.syncId!,
          event: BreakEvent(kind: r.kind, outcome: r.outcome, at: r.at),
        ),
    ];
  }

  Future<void> markEventsSynced(Iterable<String> ids) =>
      (_db.update(_db.breakEvents)..where((t) => t.syncId.isIn(ids))).write(
        const BreakEventsCompanion(synced: Value(true)),
      );

  /// Stores events that came from another device and returns how many were
  /// new. An event already here is skipped, and so is one alike (same kind
  /// and outcome) within [window]: two devices showing the same break both
  /// record it.
  Future<int> addRemoteEvents(
    Iterable<SyncedEvent> events, {
    Duration window = const Duration(minutes: 2),
  }) => _db.transaction(() async {
    var added = 0;
    for (final (:id, :event) in events) {
      final alike =
          await (_db.select(_db.breakEvents)
                ..where(
                  (t) =>
                      t.syncId.equals(id) |
                      (t.kind.equalsValue(event.kind) &
                          t.outcome.equalsValue(event.outcome) &
                          t.at.isBetweenValues(
                            event.at.subtract(window),
                            event.at.add(window),
                          )),
                )
                ..limit(1))
              .getSingleOrNull();
      if (alike != null) continue;
      await _db
          .into(_db.breakEvents)
          .insert(
            BreakEventsCompanion.insert(
              kind: event.kind,
              outcome: event.outcome,
              at: event.at,
              syncId: Value(id),
              synced: const Value(true),
            ),
          );
      added++;
    }
    return added;
  });

  /// This install's random id, created on first use. Safe to call several
  /// times at once: the first insert wins and every caller gets its id.
  Future<String> deviceId() async {
    final row = await _syncMetaQuery().getSingleOrNull();
    if (row != null) return row.deviceId;
    await _db
        .into(_db.syncMetaTable)
        .insert(
          SyncMetaTableCompanion.insert(
            id: const Value(_rowId),
            deviceId: newSyncId(),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return (await _syncMetaQuery().getSingle()).deviceId;
  }

  /// Server time of the newest downloaded event, if any.
  Future<DateTime?> eventsCursor() async {
    final ms = (await _syncMetaQuery().getSingleOrNull())?.eventsCursorMs;
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Saves the events cursor. Pass `null` to download everything again (for
  /// example after signing in to another account).
  Future<void> setEventsCursor(DateTime? at) async {
    await deviceId();
    await (_db.update(
      _db.syncMetaTable,
    )..where((t) => t.id.equals(_rowId))).write(
      SyncMetaTableCompanion(eventsCursorMs: Value(at?.millisecondsSinceEpoch)),
    );
  }

  /// Forgets what was uploaded and downloaded, so the next sync sends the
  /// whole history and fetches the account's again. Call after signing in.
  Future<void> resetSync() async {
    await _db
        .update(_db.breakEvents)
        .write(const BreakEventsCompanion(synced: Value(false)));
    await setEventsCursor(null);
  }

  SimpleSelectStatement<$SyncMetaTableTable, SyncMetaRow> _syncMetaQuery() =>
      _db.select(_db.syncMetaTable)..where((t) => t.id.equals(_rowId));

  SimpleSelectStatement<$SettingsTableTable, SettingsRow> _settingsQuery() =>
      _db.select(_db.settingsTable)..where((t) => t.id.equals(_rowId));

  static BreakSettings _settingsFromRow(SettingsRow r) {
    DayTime dayTime(int minutes) => DayTime(minutes ~/ 60, minutes % 60);
    return BreakSettings(
      activeBreak: BreakRule(
        enabled: r.activeEnabled,
        interval: Duration(seconds: r.activeIntervalSeconds),
        duration: Duration(seconds: r.activeDurationSeconds),
      ),
      microBreak: BreakRule(
        enabled: r.microEnabled,
        interval: Duration(seconds: r.microIntervalSeconds),
        duration: Duration(seconds: r.microDurationSeconds),
      ),
      activeHours: ActiveHours(
        start: dayTime(r.activeHoursStartMinutes),
        end: dayTime(r.activeHoursEndMinutes),
        enabled: r.activeHoursEnabled,
      ),
      snoozeDuration: Duration(seconds: r.snoozeSeconds),
      maxConsecutiveSnoozes: r.maxConsecutiveSnoozes,
      microSkipMargin: Duration(seconds: r.microSkipMarginSeconds),
      guidedBlink: r.guidedBlink,
      blinkCues: r.blinkCues,
    );
  }

  static SchedulerState _stateFromRow(SchedulerStateRow r) {
    final kind = r.snoozeKind;
    final until = r.snoozeUntil;
    final ongoingKind = r.ongoingKind;
    final ongoingStart = r.ongoingStartedAt;
    final ongoingSeconds = r.ongoingDurationSeconds;
    return SchedulerState(
      lastActiveBreakAt: r.lastActiveBreakAt,
      lastMicroBreakAt: r.lastMicroBreakAt,
      snooze: kind != null && until != null ? (kind: kind, until: until) : null,
      consecutiveSnoozes: r.consecutiveSnoozes,
      pausedAt: r.pausedAt,
      pausedUntil: r.pausedUntil,
      pausedIndefinitely: r.pausedIndefinitely,
      running: r.running,
      stoppedByInactivity: r.stoppedByInactivity,
      ongoingBreak:
          ongoingKind != null && ongoingStart != null && ongoingSeconds != null
          ? (
              kind: ongoingKind,
              startedAt: ongoingStart,
              duration: Duration(seconds: ongoingSeconds),
            )
          : null,
    );
  }
}
