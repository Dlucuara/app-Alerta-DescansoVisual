import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../core/core.dart';

part 'database.g.dart';

/// Restricts a table to the single row with id 1.
const _isSingleRow = CustomExpression<bool>('id = 1');

/// User settings: a single row with id 1. Durations are stored in seconds and
/// times of day in minutes since midnight.
@DataClassName('SettingsRow')
class SettingsTable extends Table {
  @override
  String get tableName => 'settings';

  IntColumn get id => integer().check(_isSingleRow)();
  BoolColumn get activeEnabled => boolean()();
  IntColumn get activeIntervalSeconds => integer()();
  IntColumn get activeDurationSeconds => integer()();
  BoolColumn get microEnabled => boolean()();
  IntColumn get microIntervalSeconds => integer()();
  IntColumn get microDurationSeconds => integer()();
  IntColumn get activeHoursStartMinutes => integer()();
  IntColumn get activeHoursEndMinutes => integer()();

  /// Added in schema 2; off (remind at any time) for existing installs.
  BoolColumn get activeHoursEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get snoozeSeconds => integer()();
  IntColumn get maxConsecutiveSnoozes => integer()();
  IntColumn get microSkipMarginSeconds => integer()();

  /// Added in schema 15 (FR-19).
  BoolColumn get guidedBlink => boolean().withDefault(const Constant(true))();
  BoolColumn get blinkCues => boolean().withDefault(const Constant(true))();

  /// Added in schema 8 for sync (ADR 0007): when this row last changed on
  /// this device (milliseconds since epoch, 0 = never), and whether that
  /// change still has to be uploaded.
  IntColumn get changedAtMs => integer().withDefault(const Constant(0))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Scheduler state that must survive restarts: a single row with id 1.
@DataClassName('SchedulerStateRow')
class SchedulerStateTable extends Table {
  @override
  String get tableName => 'scheduler_state';

  IntColumn get id => integer().check(_isSingleRow)();
  DateTimeColumn get lastActiveBreakAt => dateTime().nullable()();
  DateTimeColumn get lastMicroBreakAt => dateTime().nullable()();
  TextColumn get snoozeKind => textEnum<BreakKind>().nullable()();
  DateTimeColumn get snoozeUntil => dateTime().nullable()();
  IntColumn get consecutiveSnoozes => integer()();

  /// Added in schema 4.
  DateTimeColumn get pausedAt => dateTime().nullable()();
  DateTimeColumn get pausedUntil => dateTime().nullable()();
  BoolColumn get pausedIndefinitely => boolean()();

  /// Added in schema 7. Existing timers start stopped: the user presses
  /// "Start" once.
  BoolColumn get running => boolean().withDefault(const Constant(false))();

  /// Added in schema 9: the break in progress, shared between devices.
  TextColumn get ongoingKind => textEnum<BreakKind>().nullable()();
  DateTimeColumn get ongoingStartedAt => dateTime().nullable()();
  IntColumn get ongoingDurationSeconds => integer().nullable()();

  /// Added in schema 14: the timer stopped by itself (ADR 0011).
  BoolColumn get stoppedByInactivity =>
      boolean().withDefault(const Constant(false))();

  /// Added in schema 8 for sync (ADR 0007): when this row last changed on
  /// this device (milliseconds since epoch, 0 = never), and whether that
  /// change still has to be uploaded.
  IntColumn get changedAtMs => integer().withDefault(const Constant(0))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Look of the app (light/dark, accent color, timer style): a single row
/// with id 1. Added in schema 3; `timer_style` added in schema 6.
@DataClassName('AppearanceRow')
class AppearanceTable extends Table {
  @override
  String get tableName => 'appearance';

  IntColumn get id => integer().check(_isSingleRow)();
  BoolColumn get darkMode => boolean()();
  TextColumn get accent => textEnum<AccentColor>()();
  TextColumn get timerStyle =>
      textEnum<TimerStyle>().withDefault(Constant(TimerStyle.classic.name))();

  /// Added in schema 11; replaces [darkMode], which is kept in step for
  /// older versions of the app.
  TextColumn get themeChoice =>
      textEnum<ThemeChoice>().withDefault(Constant(ThemeChoice.system.name))();

  /// Added in schema 13.
  TextColumn get language =>
      textEnum<AppLanguage>().withDefault(Constant(AppLanguage.system.name))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Preferences of this device, not synced: a single row with id 1. Added in
/// schema 5 for the desktop, hence the name.
@DataClassName('DesktopSettingsRow')
class DesktopSettingsTable extends Table {
  @override
  String get tableName => 'desktop_settings';

  IntColumn get id => integer().check(_isSingleRow)();
  BoolColumn get startWithSystem => boolean()();

  /// Breaks wait while the user is busy. Added in schema 10.
  BoolColumn get waitWhileBusy => boolean().withDefault(const Constant(true))();

  /// Breaks fill the screen (Windows). Added in schema 12.
  BoolColumn get fullScreenBreak =>
      boolean().withDefault(const Constant(true))();

  /// When guided blinking was last shown here (`BlinkGuide.encode`). Added
  /// in schema 15.
  TextColumn get blinksShown => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Break history (RF-09). Kept forever: a few rows per day.
@DataClassName('BreakEventRow')
@TableIndex(name: 'break_events_at', columns: {#at})
@TableIndex(name: 'break_events_sync_id', columns: {#syncId}, unique: true)
class BreakEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => textEnum<BreakKind>()();
  TextColumn get outcome => textEnum<BreakOutcome>()();
  DateTimeColumn get at => dateTime()();

  /// Added in schema 8 for sync: an id shared by every device, and whether
  /// the event is already on the server.
  TextColumn get syncId => text().nullable()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();
}

/// Sync bookkeeping (ADR 0007): a single row with id 1. Added in schema 8.
@DataClassName('SyncMetaRow')
class SyncMetaTable extends Table {
  @override
  String get tableName => 'sync_meta';

  IntColumn get id => integer().check(_isSingleRow)();

  /// Random id of this install, stored with each upload.
  TextColumn get deviceId => text()();

  /// Server time of the newest downloaded event (milliseconds since epoch).
  IntColumn get eventsCursorMs => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    SettingsTable,
    SchedulerStateTable,
    BreakEvents,
    AppearanceTable,
    DesktopSettingsTable,
    SyncMetaTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database file.
  ///
  /// On Windows it lives in `%APPDATA%\DescansoVisual`, not in Documents
  /// (often synced by OneDrive, which can corrupt an open SQLite file). On
  /// Android the default location is already private to the app.
  factory AppDatabase.open() => AppDatabase(
    driftDatabase(
      name: 'descanso_visual',
      native: Platform.isWindows
          ? const DriftNativeOptions(databaseDirectory: _windowsDataDir)
          : null,
    ),
  );

  @override
  int get schemaVersion => 15;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(settingsTable, settingsTable.activeHoursEnabled);
      }
      if (from < 3) {
        await m.createTable(appearanceTable);
      }
      if (from < 4) {
        await m.addColumn(schedulerStateTable, schedulerStateTable.pausedAt);
      }
      if (from < 5) {
        await m.createTable(desktopSettingsTable);
      }
      // Before schema 3 the table is created above with the new column.
      if (from >= 3 && from < 6) {
        await m.addColumn(appearanceTable, appearanceTable.timerStyle);
      }
      if (from < 7) {
        await m.addColumn(schedulerStateTable, schedulerStateTable.running);
      }
      if (from < 8) {
        await m.addColumn(settingsTable, settingsTable.changedAtMs);
        await m.addColumn(settingsTable, settingsTable.pendingSync);
        await m.addColumn(schedulerStateTable, schedulerStateTable.changedAtMs);
        await m.addColumn(schedulerStateTable, schedulerStateTable.pendingSync);
        await m.addColumn(breakEvents, breakEvents.syncId);
        await m.addColumn(breakEvents, breakEvents.synced);
        await customStatement(
          'UPDATE break_events SET sync_id = lower(hex(randomblob(16))) '
          'WHERE sync_id IS NULL',
        );
        await m.createIndex(breakEventsSyncId);
        await m.createTable(syncMetaTable);
      }
      if (from < 9) {
        await m.addColumn(schedulerStateTable, schedulerStateTable.ongoingKind);
        await m.addColumn(
          schedulerStateTable,
          schedulerStateTable.ongoingStartedAt,
        );
        await m.addColumn(
          schedulerStateTable,
          schedulerStateTable.ongoingDurationSeconds,
        );
      }
      // Before schema 5 the table is created above with the new column.
      if (from >= 5 && from < 10) {
        await m.addColumn(
          desktopSettingsTable,
          desktopSettingsTable.waitWhileBusy,
        );
      }
      // Keeps the light or dark mode chosen before "follow the device".
      if (from >= 3 && from < 11) {
        await m.addColumn(appearanceTable, appearanceTable.themeChoice);
        await customStatement(
          "UPDATE appearance SET theme_choice = "
          "CASE WHEN dark_mode THEN 'dark' ELSE 'light' END",
        );
      }
      if (from >= 5 && from < 12) {
        await m.addColumn(
          desktopSettingsTable,
          desktopSettingsTable.fullScreenBreak,
        );
      }
      if (from >= 3 && from < 13) {
        await m.addColumn(appearanceTable, appearanceTable.language);
      }
      if (from < 14) {
        await m.addColumn(
          schedulerStateTable,
          schedulerStateTable.stoppedByInactivity,
        );
      }
      if (from < 15) {
        await m.addColumn(settingsTable, settingsTable.guidedBlink);
        await m.addColumn(settingsTable, settingsTable.blinkCues);
      }
      if (from >= 5 && from < 15) {
        await m.addColumn(
          desktopSettingsTable,
          desktopSettingsTable.blinksShown,
        );
      }
    },
  );
}

Future<Directory> _windowsDataDir() async {
  final dir = Directory('${Platform.environment['APPDATA']}\\DescansoVisual');
  return dir.create(recursive: true);
}
