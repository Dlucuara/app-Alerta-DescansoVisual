import 'package:drift/drift.dart';

import '../core/core.dart';
import 'database.dart';

/// Reads and writes settings, scheduler state and history.
class BreakRepository {
  BreakRepository(this._db);

  final AppDatabase _db;

  static const _rowId = 1;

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

  Future<void> saveSettings(BreakSettings s) {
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

  Future<void> saveSchedulerState(SchedulerState s) {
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
            darkMode: a.darkMode,
            accent: a.accent,
            timerStyle: Value(a.timerStyle),
          ),
        );
  }

  SimpleSelectStatement<$AppearanceTableTable, AppearanceRow>
  _appearanceQuery() =>
      _db.select(_db.appearanceTable)..where((t) => t.id.equals(_rowId));

  static Appearance _appearanceFromRow(AppearanceRow? r) => r == null
      ? const Appearance()
      : Appearance(
          darkMode: r.darkMode,
          accent: r.accent,
          timerStyle: r.timerStyle,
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

  SimpleSelectStatement<$DesktopSettingsTableTable, DesktopSettingsRow>
  _desktopQuery() =>
      _db.select(_db.desktopSettingsTable)..where((t) => t.id.equals(_rowId));

  // History

  Future<void> addEvent(BreakEvent e) {
    return _db
        .into(_db.breakEvents)
        .insert(
          BreakEventsCompanion.insert(
            kind: e.kind,
            outcome: e.outcome,
            at: e.at,
          ),
        );
  }

  /// Events of the local calendar day of [day], oldest first.
  Future<List<BreakEvent>> eventsOn(DateTime day) => _eventsOnQuery(day).get();

  Stream<List<BreakEvent>> watchEventsOn(DateTime day) =>
      _eventsOnQuery(day).watch();

  Selectable<BreakEvent> _eventsOnQuery(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    final query = _db.select(_db.breakEvents)
      ..where(
        (t) => t.at.isBiggerOrEqualValue(start) & t.at.isSmallerThanValue(end),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.at), (t) => OrderingTerm.asc(t.id)]);
    return query.map(
      (r) => BreakEvent(kind: r.kind, outcome: r.outcome, at: r.at),
    );
  }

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
    );
  }

  static SchedulerState _stateFromRow(SchedulerStateRow r) {
    final kind = r.snoozeKind;
    final until = r.snoozeUntil;
    return SchedulerState(
      lastActiveBreakAt: r.lastActiveBreakAt,
      lastMicroBreakAt: r.lastMicroBreakAt,
      snooze: kind != null && until != null ? (kind: kind, until: until) : null,
      consecutiveSnoozes: r.consecutiveSnoozes,
      pausedAt: r.pausedAt,
      pausedUntil: r.pausedUntil,
      pausedIndefinitely: r.pausedIndefinitely,
      running: r.running,
    );
  }
}
