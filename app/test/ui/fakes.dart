import 'dart:async';

import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/data/break_repository.dart';
import 'package:descansovisual/data/providers.dart';
import 'package:descansovisual/platform/links.dart';
import 'package:descansovisual/platform/break_alarms.dart';
import 'package:descansovisual/platform/captcha.dart';
import 'package:descansovisual/platform/desktop_shell.dart';
import 'package:descansovisual/platform/providers.dart';
import 'package:descansovisual/sync/providers.dart';
import 'package:descansovisual/sync/sync_backend.dart';
import 'package:descansovisual/ui/app.dart';
import 'package:descansovisual/ui/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// In-memory repository for widget tests.
class FakeBreakRepository implements BreakRepository {
  BreakSettings settings = const BreakSettings();
  SchedulerState schedulerState = const SchedulerState();
  final events = <BreakEvent>[];
  Appearance appearance = const Appearance();
  final _changes = StreamController<void>.broadcast();

  // Sync bookkeeping, in memory.
  DateTime settingsChangedAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool settingsPending = false;
  bool settingsSaved = false;
  DateTime stateChangedAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool statePending = false;
  bool stateSaved = false;
  final eventIds = <String>[];
  final syncedIds = <String>{};
  DateTime? cursor;

  /// Time stamped on local changes.
  DateTime Function() now = DateTime.now;

  @override
  void Function()? onLocalChange;

  @override
  Future<BreakSettings> loadSettings() async => settings;

  @override
  Stream<BreakSettings> watchSettings() async* {
    yield settings;
    await for (final _ in _changes.stream) {
      yield settings;
    }
  }

  @override
  Future<void> saveSettings(BreakSettings s) async {
    settings = s;
    settingsSaved = true;
    settingsChangedAt = now();
    settingsPending = true;
    _changes.add(null);
    onLocalChange?.call();
  }

  @override
  Future<Appearance> loadAppearance() async => appearance;

  @override
  Stream<Appearance> watchAppearance() async* {
    yield appearance;
    await for (final _ in _changes.stream) {
      yield appearance;
    }
  }

  @override
  Future<void> saveAppearance(Appearance a) async {
    appearance = a;
    _changes.add(null);
  }

  bool startWithSystem = true;

  @override
  Future<bool> loadStartWithSystem() async => startWithSystem;

  @override
  Stream<bool> watchStartWithSystem() async* {
    yield startWithSystem;
    await for (final _ in _changes.stream) {
      yield startWithSystem;
    }
  }

  @override
  Future<void> saveStartWithSystem(bool value) async {
    startWithSystem = value;
    _changes.add(null);
  }

  bool waitWhileBusy = true;

  @override
  Stream<bool> watchWaitWhileBusy() async* {
    yield waitWhileBusy;
    await for (final _ in _changes.stream) {
      yield waitWhileBusy;
    }
  }

  @override
  Future<void> saveWaitWhileBusy(bool value) async {
    waitWhileBusy = value;
    _changes.add(null);
  }

  bool fullScreenBreak = true;

  @override
  Stream<bool> watchFullScreenBreak() async* {
    yield fullScreenBreak;
    await for (final _ in _changes.stream) {
      yield fullScreenBreak;
    }
  }

  @override
  Future<void> saveFullScreenBreak(bool value) async {
    fullScreenBreak = value;
    _changes.add(null);
  }

  /// Guided blinking (FR-19) only shows in tests that ask for it.
  bool allowBlink = false;

  /// The app's clock, set by [pumpApp].
  DateTime Function() appClock = DateTime.now;
  List<DateTime> blinksShown = [];

  @override
  Future<List<DateTime>> loadBlinksShown() async =>
      allowBlink ? blinksShown : [appClock()];

  @override
  Future<void> saveBlinksShown(List<DateTime> shown) async =>
      blinksShown = shown;

  @override
  Future<SchedulerState> loadSchedulerState() async => schedulerState;

  @override
  Future<void> saveSchedulerState(SchedulerState s) async {
    schedulerState = s;
    stateSaved = true;
    stateChangedAt = now();
    statePending = true;
    onLocalChange?.call();
  }

  @override
  Future<void> addEvent(BreakEvent e) async {
    events.add(e);
    eventIds.add(newSyncId());
    _changes.add(null);
    onLocalChange?.call();
  }

  @override
  Future<Stamped<BreakSettings>?> settingsForSync() async => settingsSaved
      ? (
          value: settings,
          changedAt: settingsChangedAt,
          pending: settingsPending,
        )
      : null;

  @override
  Future<bool> applyRemoteSettings(
    BreakSettings s,
    DateTime changedAt, {
    bool unlessPending = false,
  }) async {
    if (settingsSaved &&
        (!changedAt.isAfter(settingsChangedAt) ||
            (unlessPending && settingsPending))) {
      return false;
    }
    settings = s;
    settingsSaved = true;
    settingsChangedAt = changedAt;
    settingsPending = false;
    _changes.add(null);
    return true;
  }

  @override
  Future<void> markSettingsSynced(DateTime changedAt) async {
    if (changedAt == settingsChangedAt) settingsPending = false;
  }

  @override
  Future<Stamped<SchedulerState>?> schedulerStateForSync() async => stateSaved
      ? (
          value: schedulerState,
          changedAt: stateChangedAt,
          pending: statePending,
        )
      : null;

  @override
  Future<bool> applyRemoteSchedulerState(
    SchedulerState s,
    DateTime changedAt, {
    bool unlessPending = false,
  }) async {
    if (stateSaved &&
        (!changedAt.isAfter(stateChangedAt) ||
            (unlessPending && statePending))) {
      return false;
    }
    schedulerState = s;
    stateSaved = true;
    stateChangedAt = changedAt;
    statePending = false;
    return true;
  }

  @override
  Future<void> markSchedulerStateSynced(DateTime changedAt) async {
    if (changedAt == stateChangedAt) statePending = false;
  }

  @override
  Future<List<SyncedEvent>> unsyncedEvents() async => [
    for (var i = 0; i < events.length; i++)
      if (!syncedIds.contains(eventIds[i])) (id: eventIds[i], event: events[i]),
  ];

  @override
  Future<void> markEventsSynced(Iterable<String> ids) async =>
      syncedIds.addAll(ids);

  @override
  Future<int> addRemoteEvents(
    Iterable<SyncedEvent> remote, {
    Duration window = const Duration(minutes: 2),
  }) async {
    var added = 0;
    for (final (:id, :event) in remote) {
      if (eventIds.contains(id)) continue;
      events.add(event);
      eventIds.add(id);
      syncedIds.add(id);
      added++;
    }
    if (added > 0) _changes.add(null);
    return added;
  }

  @override
  Future<String> deviceId() async => 'test-device';

  @override
  Future<DateTime?> eventsCursor() async => cursor;

  @override
  Future<void> setEventsCursor(DateTime? at) async => cursor = at;

  @override
  Future<void> resetSync() async {
    syncedIds.clear();
    cursor = null;
  }

  @override
  Future<List<BreakEvent>> eventsOn(DateTime day) async => _on(day);

  @override
  Stream<List<BreakEvent>> watchEventsOn(DateTime day) async* {
    yield _on(day);
    await for (final _ in _changes.stream) {
      yield _on(day);
    }
  }

  @override
  Stream<List<BreakEvent>> watchEventsBetween(
    DateTime start,
    DateTime end,
  ) async* {
    List<BreakEvent> read() => [
      for (final e in events)
        if (!e.at.isBefore(start) && e.at.isBefore(end)) e,
    ];
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  List<BreakEvent> _on(DateTime day) => events
      .where(
        (e) =>
            e.at.year == day.year &&
            e.at.month == day.month &&
            e.at.day == day.day,
      )
      .toList();
}

/// Records what the app asks of the desktop (tray, notifications, startup).
class FakeDesktopShell implements DesktopShell {
  FakeDesktopShell({this.supportsStartWithSystem = true});

  @override
  final bool supportsStartWithSystem;

  DesktopActions? actions;
  DesktopTexts? texts;
  String? tooltip;
  TimerStatus? status;
  bool? startWithSystem;
  final calls = <String>[];

  /// Time without input the app reads; `null` like on Android.
  Duration? idle;

  @override
  Duration? idleTime() => idle;

  @override
  bool detectsBusy = true;
  bool busy = false;

  @override
  bool isBusy() => busy;

  @override
  Future<void> start(DesktopActions actions, DesktopTexts texts) async {
    this.actions = actions;
    this.texts = texts;
    calls.add('start');
  }

  @override
  void updateTexts(DesktopTexts texts) => this.texts = texts;

  @override
  void showWindow() => calls.add('showWindow');

  @override
  void updateStatus({required String tooltip, required TimerStatus status}) {
    this.tooltip = tooltip;
    this.status = status;
  }

  @override
  Future<void> notifyBreakOver({
    required String title,
    required String body,
  }) async => calls.add('breakOver:$title');

  @override
  Future<void> notifyStopped({
    required String title,
    required String body,
  }) async => calls.add('stopped:$title');

  @override
  Future<void> breakStarted({
    required String title,
    required String body,
    bool notify = true,
    bool fullScreen = false,
  }) async {
    calls.add('breakStarted:$title${notify ? '' : ':silent'}');
    this.fullScreen = fullScreen;
  }

  /// Whether the last break filled the screen.
  bool? fullScreen;

  @override
  bool get supportsFullScreenBreak => true;

  @override
  Future<void> breakEnded() async => calls.add('breakEnded');

  @override
  void blinkCue(BlinkStep step) => calls.add('blink:${step.name}');

  /// The user turned the app off in Windows' own settings.
  bool startRefused = false;

  @override
  Future<bool> setStartWithSystem(bool enabled) async {
    calls.add('startWithSystem:$enabled');
    if (enabled && startRefused) return false;
    startWithSystem = enabled;
    return true;
  }

  @override
  Future<void> dispose() async {}
}

/// A clock the test moves by hand.
class TestClock {
  TestClock(this.now);
  DateTime now;
  DateTime call() => now;
}

/// Pumps the app with fakes, in Spanish unless [locale] says otherwise.
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeBreakRepository repo,
  required TestClock clock,
  DesktopShell shell = const NoopDesktopShell(),
  BreakAlarms alarms = const NoopBreakAlarms(),
  SyncBackend? sync,
  CaptchaGate? captcha,
  Locale locale = const Locale('es'),
  Future<bool> Function(Uri page)? openLink,
  String reviewEmail = '',
}) async {
  repo.appClock = clock.call;
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        breakRepositoryProvider.overrideWithValue(repo),
        nowProvider.overrideWithValue(clock.call),
        desktopShellProvider.overrideWithValue(shell),
        breakAlarmsProvider.overrideWithValue(alarms),
        syncBackendProvider.overrideWithValue(sync),
        captchaProvider.overrideWithValue(captcha),
        reviewEmailProvider.overrideWithValue(reviewEmail),
        if (openLink != null) openLinkProvider.overrideWithValue(openLink),
      ],
      child: const DescansoVisualApp(),
    ),
  );
  await tester.pump();
}

/// Records what the app asks of the system alarms.
class FakeBreakAlarms implements BreakAlarms {
  final calls = <String>[];
  bool exact = true;
  bool overlay = false;
  DateTime? scheduledAt;
  BreakPlan? plan;
  BreakPlan? startedPlan;
  final pendingResults = <BreakResult>[];
  void Function()? resultsCallback;

  @override
  Future<void> blinkCue(BlinkStep step) async =>
      calls.add('blink:${step.name}');

  @override
  bool get isSupported => true;

  @override
  Future<void> requestNotificationPermission() async =>
      calls.add('requestNotificationPermission');

  @override
  Future<void> schedule(DateTime at, BreakPlan plan) async {
    scheduledAt = at;
    this.plan = plan;
    calls.add('schedule');
  }

  @override
  Future<void> cancel() async {
    scheduledAt = null;
    calls.add('cancel');
  }

  @override
  Future<bool> startBreak(BreakPlan plan) async {
    calls.add('startBreak');
    if (!overlay) return false;
    startedPlan = plan;
    return true;
  }

  /// Ends the overlay break as Android would.
  void endOverlayBreak(BreakOutcome outcome, DateTime at) {
    final plan = startedPlan!;
    startedPlan = null;
    pendingResults.add((kind: plan.kind, outcome: outcome, at: at));
    resultsCallback?.call();
  }

  @override
  Future<List<BreakResult>> takeResults() async {
    final results = [...pendingResults];
    pendingResults.clear();
    return results;
  }

  @override
  set onResults(void Function()? callback) => resultsCallback = callback;

  String? token;

  @override
  Future<String?> pushToken() async => token;

  /// The account given by [setPushAccount].
  String? pushAccount;

  @override
  Future<void> setPushAccount(String? userId) async => pushAccount = userId;

  @override
  Future<bool> isBreakShowing() async => startedPlan != null;

  bool busy = false;

  @override
  Future<bool> isBusy() async => busy;

  @override
  Future<void> endBreak() async {
    startedPlan = null;
    calls.add('endBreak');
  }

  @override
  Future<bool> canDrawOverlays() async => overlay;

  @override
  Future<void> openOverlaySettings() async => calls.add('openOverlaySettings');

  DateTime? breakEndAt;
  BreakTexts? breakEndTexts;

  @override
  Future<void> scheduleBreakEnd(DateTime at, BreakTexts texts) async {
    breakEndAt = at;
    breakEndTexts = texts;
    calls.add('scheduleBreakEnd');
  }

  @override
  Future<void> cancelBreakEnd() async {
    breakEndAt = null;
    calls.add('cancelBreakEnd');
  }

  @override
  Future<bool> canScheduleExact() async => exact;

  @override
  Future<void> openExactAlarmSettings() async =>
      calls.add('openExactAlarmSettings');
}

/// Advances the fake clock and the test timers together.
Future<void> advance(WidgetTester tester, TestClock clock, Duration d) async {
  final step = const Duration(seconds: 1);
  for (var t = Duration.zero; t < d; t += step) {
    clock.now = clock.now.add(step);
    await tester.pump(step);
  }
}

/// Unmounts the app so periodic timers stop before the test ends.
Future<void> unmount(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox());
