import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../platform/break_alarms.dart';
import '../platform/desktop_shell.dart';
import '../platform/providers.dart';
import 'break_controller.dart';
import 'break_screen.dart';
import 'format.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'providers.dart';
import 'settings_screen.dart';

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
  BreakAlarms get _alarms => ref.read(breakAlarmsProvider);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycleChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startDesktop();
      if (_alarms.isSupported) {
        _alarms.requestNotificationPermission();
        _alarms.cancel();
      }
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// While the app is in the foreground its own timer shows the break; in
  /// the background a system alarm does (Android, ADR 0008).
  void _onLifecycleChange(AppLifecycleState state) {
    if (!_alarms.isSupported) return;
    switch (state) {
      case AppLifecycleState.resumed:
        _alarms.cancel();
        ref.invalidate(exactAlarmsProvider);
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
    final next = ref.read(breakControllerProvider).value?.nextBreak;
    if (next == null || !mounted) {
      await _alarms.cancel();
      return;
    }
    final l10n = AppLocalizations.of(context);
    await _alarms.schedule(
      next.at,
      BreakAlarmTexts(
        title: next.kind == BreakKind.active
            ? l10n.breakActiveTitle
            : l10n.breakMicroTitle,
        body: l10n.notificationBody,
        action: l10n.startNow,
        channel: l10n.alarmChannelName,
        countdownTitle: next.kind == BreakKind.active
            ? l10n.nextActiveBreak
            : l10n.nextMicroBreak,
        countdownBody: l10n.atTime(formatTime(context, next.at)),
        countdownChannel: l10n.countdownChannelName,
      ),
    );
  }

  Future<void> _startDesktop() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    await _shell.start(
      this,
      DesktopTexts(
        open: l10n.trayOpen,
        startBreak: l10n.startNow,
        pause30min: l10n.trayPause30min,
        pause1h: l10n.trayPause1h,
        resume: l10n.resume,
        start: l10n.start,
        stop: l10n.stop,
        quit: l10n.trayQuit,
      ),
    );
    if (_shell.supportsStartWithSystem) {
      final enabled = await ref
          .read(breakRepositoryProvider)
          .loadStartWithSystem();
      await _shell.setStartWithSystem(enabled);
    }
  }

  Future<void> _maybeStartBreak(DateTime now) async {
    if (_breakOpen) return;
    final due = ref.read(breakControllerProvider).value?.nextBreak;
    if (due == null || now.isBefore(due.at)) return;
    _breakOpen = true;
    // The device may have slept: restart stale counts before showing it.
    final session = await ref.read(breakControllerProvider.notifier).refresh();
    final next = session.nextBreak;
    if (mounted && next != null && !ref.read(nowProvider)().isBefore(next.at)) {
      await _runBreak(next.kind, next.duration);
    }
    _breakOpen = false;
  }

  /// Notifies, brings the window to the front and shows the break screen.
  /// When the break ends on time, tells the user so they can come back.
  Future<void> _runBreak(
    BreakKind kind,
    Duration duration, {
    bool notify = true,
  }) async {
    final l10n = AppLocalizations.of(context);
    final breakOver = BreakEndTexts(
      title: l10n.breakOverTitle,
      body: l10n.breakOverBody,
      channel: l10n.breakOverChannelName,
    );
    await _shell.breakStarted(
      notify: notify,
      title: kind == BreakKind.active
          ? l10n.breakActiveTitle
          : l10n.breakMicroTitle,
      body: l10n.notificationBody,
    );
    // Android: a system alarm, so it sounds even with the screen off.
    if (_alarms.isSupported) {
      await _alarms.scheduleBreakEnd(
        ref.read(nowProvider)().add(duration),
        breakOver,
      );
    }
    if (!mounted) return;
    final outcome = await showBreakScreen(
      context,
      kind: kind,
      duration: duration,
    );
    await _shell.breakEnded();
    if (outcome == BreakOutcome.completed) {
      await _shell.notifyBreakOver(
        title: breakOver.title,
        body: breakOver.body,
      );
    } else if (_alarms.isSupported) {
      await _alarms.cancelBreakEnd();
    }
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
    ).whenComplete(() => _breakOpen = false);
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
    ref.listen(tickerProvider, (_, next) {
      final now = next.value;
      if (now == null) return;
      _updateTray(now);
      _maybeStartBreak(now);
    });

    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: switch (_tab) {
        0 => HomeScreen(onStartBreak: startBreakNow),
        1 => const HistoryScreen(),
        _ => const SettingsScreen(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.timer_outlined),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history),
            label: l10n.navHistory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
