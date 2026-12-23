import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../platform/break_alarms.dart';
import '../platform/desktop_shell.dart';
import '../platform/providers.dart';
import '../sync/providers.dart';
import 'break_controller.dart';
import 'break_screen.dart';
import 'format.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'providers.dart';
import 'settings_screen.dart';
import 'theme.dart';

/// Bottom navigation (Home, History, Settings). While the app runs, it also
/// opens the break screen when the next break is due and keeps the desktop
/// tray (Windows) up to date.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> implements DesktopActions {
  int _tab = 0;
  bool _breakOpen = false;

  late final AppLifecycleListener _lifecycle;

  DesktopShell get _shell => ref.read(desktopShellProvider);
  late final BreakAlarms _alarms = ref.read(breakAlarmsProvider);
  StreamSubscription<void>? _remoteChanges;
  final _away = AwayDetector();
  final _busy = BusyGate();
  final _inactivity = InactivityDetector();

  /// The countdown stopped by itself; the user hears about it when back.
  bool _stoppedNotice = false;

  @override
  void initState() {
    super.initState();
    _alarms.onResults = _drainResults;
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycleChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startDesktop();
      _startSync();
      if (_alarms.isSupported) {
        _alarms.requestNotificationPermission();
        _alarms.cancel();
        _drainResults();
      }
    });
  }

  @override
  void dispose() {
    _alarms.onResults = null;
    _remoteChanges?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  /// While the app is in the foreground its own timer shows the break; in
  /// the background a system alarm does (Android, ADR 0008).
  void _onLifecycleChange(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(syncServiceProvider)?.sync();
    }
    if (!_alarms.isSupported) return;
    switch (state) {
      case AppLifecycleState.resumed:
        _forgetEndedOverlay();
        _alarms.cancel();
        ref.invalidate(exactAlarmsProvider);
        ref.invalidate(overlayAllowedProvider);
        _drainResults();
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _scheduleAlarm();
      case AppLifecycleState.inactive:
        break;
    }
  }

  Future<void> _scheduleAlarm() async {
    // During a break the "break over" alarm is what matters.
    if (_breakOpen) return;
    final session = ref.read(breakControllerProvider).value;
    final next = session?.nextBreak;
    if (session == null || next == null || !mounted) {
      await _alarms.cancel();
      return;
    }
    await _alarms.schedule(
      next.at,
      _plan(session, next.kind, next.duration, start: next.at),
    );
  }

  bool get _inForeground => switch (WidgetsBinding.instance.lifecycleState) {
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => false,
    _ => true,
  };

  Future<void>? _draining;

  /// Records the breaks Android ran on its own (overlay) and, if the app is
  /// in the background, schedules the next one from the updated state.
  Future<void> _drainResults() =>
      _draining ??= _drain().whenComplete(() => _draining = null);

  Future<void> _drain() async {
    final results = await _alarms.takeResults();
    if (results.isEmpty) return;
    final controller = ref.read(breakControllerProvider.notifier);
    for (final r in results) {
      await controller.recordOutcome(r.kind, r.outcome, at: r.at);
    }
    _overlayBreak = false;
    _breakOpen = false;
    _breakState = null;
    if (!mounted) return;
    if (_inForeground) {
      await _alarms.cancel();
    } else {
      await _scheduleAlarm();
    }
  }

  /// Whether the running break is the Android overlay (it ends outside the
  /// app; [_drain] then clears [_breakOpen]).
  bool _overlayBreak = false;

  /// Clears the overlay break if Android no longer shows it without a
  /// result to record (it ended on another device, by push): otherwise
  /// this device would skip every later break.
  Future<void> _forgetEndedOverlay() async {
    if (!_overlayBreak || !_alarms.isSupported) return;
    await _drainResults();
    if (!_overlayBreak || await _alarms.isBreakShowing()) return;
    _overlayBreak = false;
    _breakOpen = false;
    _breakState = null;
  }

  /// What Android needs to run a break of [kind] starting at [start] and to
  /// schedule the next one if the app is not running then.
  BreakPlan _plan(
    BreakSession session,
    BreakKind kind,
    Duration duration, {
    required DateTime start,
  }) {
    final l10n = AppLocalizations.of(context);
    final look = ref.read(appearanceProvider).value ?? const Appearance();
    return BreakPlan(
      kind: kind,
      duration: duration,
      timerStyle: look.timerStyle,
      accent: look.accent,
      language: look.language,
      texts: _texts(l10n),
      waitWhileBusy: _waitWhileBusy,
      guidedBlink: session.settings.guidedBlink,
      blinkCues: session.settings.blinkCues,
      followUp: followUpOf(session, kind, start.add(duration)),
    );
  }

  BreakTexts _texts(AppLocalizations l10n) => BreakTexts(
    activeTitle: l10n.breakActiveTitle,
    microTitle: l10n.breakMicroTitle,
    body: l10n.notificationBody,
    action: l10n.startNow,
    channel: l10n.alarmChannelName,
    nextActive: l10n.nextActiveBreak,
    nextMicro: l10n.nextMicroBreak,
    atTimePattern: l10n.atTime('%s'),
    countdownChannel: l10n.countdownChannelName,
    endsAtPattern: l10n.breakEndsAt('%s'),
    ongoingChannel: l10n.ongoingChannelName,
    breakOverTitle: l10n.breakOverTitle,
    breakOverBody: l10n.breakOverBody,
    breakOverChannel: l10n.breakOverChannelName,
  );

  /// Follows the user's other devices (ADR 0007).
  void _startSync() {
    final sync = ref.read(syncServiceProvider);
    if (sync == null || !mounted) return;
    _remoteChanges = sync.remoteChanges.listen((_) => _onRemoteChange());
    sync.start();
  }

  /// Completes to close the open break screen when the break ended on
  /// another device.
  Completer<void>? _closeBreak;

  /// Scheduler state when the break started here; `null` without a break.
  SchedulerState? _breakState;

  /// Another device changed the settings, the countdown or the history.
  Future<void> _onRemoteChange() async {
    await ref.read(breakControllerProvider.notifier).reload();
    if (!mounted) return;
    final session = ref.read(breakControllerProvider).value;
    if (session == null) return;
    final st = session.schedulerState;
    // The break showing here was completed, snoozed or skipped elsewhere
    // (or the timer was paused or stopped there): its outcome cleared the
    // shared ongoing break.
    if (_breakState != null && st.ongoingBreak == null && st != _breakState) {
      final close = _closeBreak;
      if (close != null && !close.isCompleted) close.complete();
      if (_overlayBreak) {
        await _alarms.endBreak();
        _overlayBreak = false;
        _breakOpen = false;
        _breakState = null;
      }
    }
    await _forgetEndedOverlay();
    // A break started on another device shows here too.
    debugPrint(
      'Sync: remote change; ongoing break: ${st.ongoingBreak}, '
      'break open here: $_breakOpen',
    );
    await _maybeStartBreak(ref.read(nowProvider)());
    if (_alarms.isSupported && !_inForeground) await _scheduleAlarm();
  }

  DesktopTexts _desktopTexts(AppLocalizations l10n) => DesktopTexts(
    open: l10n.trayOpen,
    startBreak: l10n.startNow,
    pause30min: l10n.trayPause30min,
    pause1h: l10n.trayPause1h,
    resume: l10n.resume,
    start: l10n.start,
    stop: l10n.stop,
    quit: l10n.trayQuit,
  );

  bool _desktopStarted = false;

  /// Also runs when the app's language changes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l10n = AppLocalizations.of(context);
    if (_desktopStarted) _shell.updateTexts(_desktopTexts(l10n));
  }

  Future<void> _startDesktop() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    _desktopStarted = true;
    await _shell.start(this, _desktopTexts(l10n));
    if (_shell.supportsStartWithSystem) {
      final enabled = await ref
          .read(breakRepositoryProvider)
          .loadStartWithSystem();
      await _shell.setStartWithSystem(enabled);
    }
  }

  /// Shows the break that is due, or joins the one in progress on another
  /// device.
  Future<void> _maybeStartBreak(DateTime now) async {
    if (_breakOpen) return;
    final session = ref.read(breakControllerProvider).value;
    if (session == null) return;
    final ongoing = BreakScheduler.ongoingAt(session.schedulerState, now);
    final due = session.nextBreak;
    final waiting = ref.read(breakWaitingProvider.notifier);
    if (ongoing == null && (due == null || now.isBefore(due.at))) {
      waiting.set(false);
      return;
    }
    // Busy: the break waits here; the user's other devices decide on their
    // own whether to show it.
    final busy = await _checkBusy(now);
    // Another call may have started it meanwhile.
    if (!mounted || _breakOpen) return;
    waiting.set(busy);
    if (busy) return;
    // Away from the computer for at least the break: it counts as the break
    // when the user is back (see [_checkAway]); nothing to show.
    if (ongoing == null &&
        due != null &&
        (_idleTime(now) ?? Duration.zero) >= due.duration) {
      return;
    }
    _breakOpen = true;
    // A break Android just ended may not be recorded yet.
    if (_alarms.isSupported) await _drainResults();
    // The device may have slept: restart stale counts before showing it.
    final fresh = await ref.read(breakControllerProvider.notifier).refresh();
    final t = ref.read(nowProvider)();
    final join = BreakScheduler.ongoingAt(fresh.schedulerState, t);
    final next = fresh.nextBreak;
    if (mounted) {
      if (join != null) {
        await _runBreak(join.kind, join.duration, startedAt: join.startedAt);
      } else if (next != null && !t.isBefore(next.at)) {
        await _runBreak(next.kind, next.duration);
      }
    }
    if (!_overlayBreak) _breakOpen = false;
  }

  /// Shows the break: on Android over other apps when allowed (it then ends
  /// outside the app, see [_drain]); otherwise the app's own break screen,
  /// after notifying and bringing the window to the front. When the break
  /// ends on time, tells the user so they can come back.
  ///
  /// A new break is shared so the user's other devices show it too; one
  /// that started on another device at [startedAt] shows for what is left.
  Future<void> _runBreak(
    BreakKind kind,
    Duration fullDuration, {
    bool notify = true,
    DateTime? startedAt,
  }) async {
    final l10n = AppLocalizations.of(context);
    if (startedAt == null) {
      await ref
          .read(breakControllerProvider.notifier)
          .beginBreak(kind, fullDuration);
      if (!mounted) return;
    }
    final session = ref.read(breakControllerProvider).value;
    final start = ref.read(nowProvider)();
    final left = (startedAt ?? start).add(fullDuration).difference(start);
    // Never more than the whole break, also when the clock of the device
    // that started it is ahead of this one.
    final duration = left < fullDuration ? left : fullDuration;
    if (duration <= Duration.zero) return;
    _breakState = session?.schedulerState;
    if (_alarms.isSupported && session != null) {
      final plan = _plan(session, kind, duration, start: start);
      if (await _alarms.startBreak(plan)) {
        _overlayBreak = true;
        return;
      }
      if (!mounted) return;
    }
    final blink = await _blinkFor(session, kind, duration, start);
    if (!mounted) return;
    final texts = _texts(l10n);
    await _shell.breakStarted(
      notify: notify,
      title: kind == BreakKind.active
          ? l10n.breakActiveTitle
          : l10n.breakMicroTitle,
      body: l10n.notificationBody,
      fullScreen: ref.read(fullScreenBreakProvider).value ?? true,
    );
    // Android: a system alarm, so it sounds even with the screen off.
    if (_alarms.isSupported) {
      await _alarms.scheduleBreakEnd(start.add(duration), texts);
    }
    if (!mounted) return;
    final close = _closeBreak = Completer<void>();
    final outcome = await showBreakScreen(
      context,
      kind: kind,
      duration: duration,
      closed: close.future,
      blink: blink,
      onBlinkCue: _alarms.isSupported ? _alarms.blinkCue : _shell.blinkCue,
    );
    _closeBreak = null;
    _breakState = null;
    await _shell.breakEnded();
    if (outcome == BreakOutcome.completed) {
      await _shell.notifyBreakOver(
        title: texts.breakOverTitle,
        body: texts.breakOverBody,
      );
    } else if (_alarms.isSupported) {
      await _alarms.cancelBreakEnd();
    }
  }

  /// How this break guides the blinking (FR-19), or `null` if it does not:
  /// up to three a day, as remembered on this device. The Android overlay
  /// decides on its own, with the app closed too.
  Future<BlinkCue?> _blinkFor(
    BreakSession? session,
    BreakKind kind,
    Duration duration,
    DateTime now,
  ) async {
    final settings = session?.settings;
    if (settings == null || !settings.guidedBlink || kind != BreakKind.active) {
      return null;
    }
    final repo = ref.read(breakRepositoryProvider);
    final shown = await repo.loadBlinksShown();
    if (!BlinkGuide.isDue(shown, now, duration: duration)) return null;
    await repo.saveBlinksShown(BlinkGuide.remember(shown, now));
    if (!settings.blinkCues) return BlinkCue.none;
    return _alarms.isSupported ? BlinkCue.vibration : BlinkCue.sound;
  }

  Future<void> _onTick(DateTime now) async {
    _updateTray(now);
    if (_shell.detectsBusy) await _checkBusy(now);
    if (!mounted) return;
    await _checkInactive(now);
    if (!mounted) return;
    await _checkAway(now);
    if (mounted) await _maybeStartBreak(ref.read(nowProvider)());
  }

  bool get _waitWhileBusy => ref.read(waitWhileBusyProvider).value ?? true;

  /// Whether a break should wait because the user is, or just was, busy.
  Future<bool> _checkBusy(DateTime now) async {
    // On the desktop also when breaks do not wait, for [_checkInactive].
    if (!_waitWhileBusy && !_shell.detectsBusy) return false;
    final busy = _alarms.isSupported ? await _alarms.isBusy() : _shell.isBusy();
    return _busy.update(busy: busy, now: now) && _waitWhileBusy;
  }

  /// Windows: stops the countdown on every device when nobody used this
  /// computer for two hours, and says so when the user is back (ADR 0011).
  /// A video or a meeting counts as use.
  Future<void> _checkInactive(DateTime now) async {
    final input = _shell.idleTime();
    final session = ref.read(breakControllerProvider).value;
    if (input == null || session == null || _breakOpen) return;
    final st = session.schedulerState;
    if (_stoppedNotice && input < const Duration(minutes: 1)) {
      _stoppedNotice = false;
      if (st.stoppedByInactivity) await _notifyStopped();
      return;
    }
    if (BreakScheduler.ongoingAt(st, now) != null) return;
    final free = _busy.freeFor(now);
    final inactive = _inactivity.update(
      idle: free != null && free < input ? free : input,
      now: now,
      counting:
          st.running && !BreakScheduler(session.settings).isPaused(st, now),
      hours: session.settings.activeHours,
    );
    if (!inactive) return;
    debugPrint('Nobody used this computer: the countdown stops');
    _stoppedNotice = true;
    await ref.read(breakControllerProvider.notifier).stop(byInactivity: true);
  }

  Future<void> _notifyStopped() {
    final l10n = AppLocalizations.of(context);
    return _shell.notifyStopped(
      title: l10n.timerStoppedInactive,
      body: l10n.timerStoppedInactiveBody,
    );
  }

  /// Time without keyboard or mouse input, not counting time the user was
  /// busy: someone watching a full-screen video is not away.
  Duration? _idleTime(DateTime now) {
    final idle = _shell.idleTime();
    final free = _waitWhileBusy ? _busy.freeFor(now) : null;
    return idle != null && free != null && free < idle ? free : idle;
  }

  /// Windows: when the user comes back after being away from the computer
  /// at least as long as a break, records that break so the count starts
  /// over (the break due meanwhile was not shown, see [_maybeStartBreak]).
  /// With a phone linked, only if that break came due while away: before
  /// that the user may have been on the phone.
  Future<void> _checkAway(DateTime now) async {
    final idle = _idleTime(now);
    if (idle == null) return;
    final away = _away.update(idle);
    if (away == null || _breakOpen) return;
    final kind = await ref
        .read(breakControllerProvider.notifier)
        .recordAway(
          away,
          phoneLinked: ref.read(syncServiceProvider)?.phoneLinked ?? false,
        );
    if (kind != null) debugPrint('Away for $away: counted as a $kind break');
  }

  void _updateTray(DateTime now) {
    final session = ref.read(breakControllerProvider).value;
    if (session == null) return;
    final l10n = AppLocalizations.of(context);
    final st = session.schedulerState;
    final TimerStatus timer;
    if (!st.running) {
      timer = TimerStatus.stopped;
    } else if (BreakScheduler(session.settings).isPaused(st, now)) {
      timer = TimerStatus.paused;
    } else {
      timer = TimerStatus.running;
    }
    final next = session.nextBreak;
    final pausedUntil = st.pausedUntil;
    final String status;
    if (timer == TimerStatus.stopped) {
      status = l10n.timerStopped;
    } else if (timer == TimerStatus.paused && pausedUntil != null) {
      status = l10n.pausedUntil(formatTime(context, pausedUntil));
    } else if (next == null) {
      status = l10n.noBreaksScheduled;
    } else if (ref.read(breakWaitingProvider)) {
      status = l10n.trayBreakWaiting;
    } else {
      final left = next.at.difference(now);
      final minutes = (left.inSeconds / 60).ceil().clamp(1, 1 << 30);
      status = next.kind == BreakKind.active
          ? l10n.trayNextActiveIn(minutes)
          : l10n.trayNextMicroIn(minutes);
    }
    _shell.updateStatus(tooltip: '${l10n.appTitle} · $status', status: timer);
  }

  // DesktopActions (tray menu and notifications).

  @override
  void openWindow() => _shell.showWindow();

  @override
  void startBreakNow() {
    if (_breakOpen) return;
    final session = ref.read(breakControllerProvider).value;
    if (session == null) return;
    _breakOpen = true;
    _runBreak(
      BreakKind.active,
      session.settings.activeBreak.duration,
      notify: false,
    ).whenComplete(() {
      if (!_overlayBreak) _breakOpen = false;
    });
  }

  @override
  void pause(Duration duration) =>
      ref.read(breakControllerProvider.notifier).pause(duration: duration);

  @override
  void resume() => ref.read(breakControllerProvider.notifier).resume();

  @override
  void start() => ref.read(breakControllerProvider.notifier).start();

  @override
  void stop() => ref.read(breakControllerProvider.notifier).stop();

  @override
  Widget build(BuildContext context) {
    // Keeps these settings loaded for [_waitWhileBusy] and [_runBreak].
    ref.listen(waitWhileBusyProvider, (_, _) {});
    ref.listen(fullScreenBreakProvider, (_, _) {});
    ref.listen(tickerProvider, (_, next) {
      final now = next.value;
      if (now == null) return;
      _onTick(now);
    });

    final l10n = AppLocalizations.of(context);
    final home = _tab == 0;
    // Home draws its own sky up to the status bar, with a Settings button;
    // History gets a bar with its name and the same button.
    return Scaffold(
      appBar: home
          ? null
          : AppBar(
              title: Text(l10n.navHistory),
              actions: const [SettingsButton(), SizedBox(width: 8)],
            ),
      body: home
          ? HomeScreen(onStartBreak: startBreakNow)
          : const HistoryScreen(),
      // Under Home's sky the bar floats on the dark land.
      bottomNavigationBar: home
          ? Theme(
              data: groundTheme(context),
              child: _FloatingNav(tab: _tab, onTab: _selectTab),
            )
          : _FloatingNav(tab: _tab, onTab: _selectTab),
    );
  }

  void _selectTab(int i) => setState(() => _tab = i);
}

/// Home and History in a pill that floats above the bottom edge.
class _FloatingNav extends StatelessWidget {
  const _FloatingNav({required this.tab, required this.onTab});

  final int tab;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final ground = Theme.of(context).brightness == Brightness.dark
        ? scheme.surfaceContainer
        : scheme.surface;
    return ColoredBox(
      color: ground,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Material(
                color: scheme.surfaceContainerHigh,
                shape: StadiumBorder(
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: NavigationBar(
                  height: 72,
                  backgroundColor: Colors.transparent,
                  indicatorColor: scheme.primary,
                  elevation: 0,
                  selectedIndex: tab,
                  onDestinationSelected: onTab,
                  destinations: [
                    NavigationDestination(
                      icon: const Icon(Icons.timer_outlined),
                      selectedIcon: Icon(
                        Icons.timer_outlined,
                        color: scheme.onPrimary,
                      ),
                      label: l10n.navHome,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.history),
                      selectedIcon: Icon(
                        Icons.history,
                        color: scheme.onPrimary,
                      ),
                      label: l10n.navHistory,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The break that follows one of [kind] ending at [end], assuming it runs to
/// its end, so Android can schedule it with the app closed (ADR 0009).
/// `repeat` is true only when every following break is alike: no 20-20-20
/// breaks, no active hours and no pause.
FollowUp? followUpOf(BreakSession session, BreakKind kind, DateTime end) {
  final f = BreakScheduler(session.settings)
      .followUpAfter(session.schedulerState, kind, end);
  if (f == null) return null;
  return FollowUp(
    delay: f.delay,
    kind: f.kind,
    duration: f.duration,
    repeat: f.repeat,
  );
}
