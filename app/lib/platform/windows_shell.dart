import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:tray_manager/tray_manager.dart' as tray;
import 'package:window_manager/window_manager.dart' as win;

import '../core/core.dart';
import 'desktop_shell.dart';
import 'windows_busy.dart';
import 'windows_idle.dart';
import 'windows_startup_task.dart';
import 'windows_tones.dart';

/// Windows integration (RF-03, RF-08): tray icon with remaining time and a
/// menu, Windows notifications, bringing the window to the front for a break,
/// and starting with Windows (hidden, with `--hidden`). The close button
/// hides the window to the tray; "Quit" in the tray menu ends the app.
class WindowsShell implements DesktopShell {
  WindowsShell();

  static const _appName = 'Off Screen';
  // Internal ids keep the original name so notifications, the autostart
  // entry and the data folder carry over from earlier versions.
  static const _appUserModelId = 'Dlucuara.DescansoVisual';
  static const _notificationGuid = '0f9c4f5e-6b0a-4f63-9a43-5f8f3c1d2e71';
  static const _breakNotificationId = 1;
  static const _breakOverNotificationId = 2;
  static const _stoppedNotificationId = 3;

  /// The "Start" button of a notification.
  static const _startAction = 'start';

  final _notifications = FlutterLocalNotificationsPlugin();
  tray.TrayIcon? _trayIcon;
  DesktopActions? _actions;
  DesktopTexts? _texts;
  TimerStatus? _menuStatus;
  String? _tooltip;
  final _idle = WindowsIdle.open();
  final _busy = WindowsBusy.open();
  late final _tones = WindowsTones.open();

  /// Native menus and items must outlive the Dart objects' scope: if they
  /// were garbage collected, Windows would be left with freed menus. Menus
  /// are only rebuilt when pause state changes, so keeping them is cheap.
  final _menuObjects = <Object>[];

  /// The app window, found once and kept. nativeapi finds the "current"
  /// window through the active window, which does not exist while the app
  /// is hidden in the tray, so it must be resolved early and remembered.
  win.Window? _cachedWindow;

  win.Window? get _window =>
      _cachedWindow ??= win.WindowManager.instance.getCurrent();

  static void _log(String message) {
    if (kDebugMode) debugPrint('[WindowsShell] $message');
  }

  /// Only release builds start with Windows. A development build left in
  /// the Run key would start hidden at every sign-in and lock its own .exe,
  /// so `flutter run` could neither rebuild it nor open a new window (the
  /// single-instance check hands over to the old one).
  @override
  bool get supportsStartWithSystem => kReleaseMode;

  @override
  Duration? idleTime() => _idle?.read();

  @override
  bool get detectsBusy => _busy != null;

  /// While the break fills the screen, the full-screen app is this one.
  @override
  bool isBusy() =>
      (_fullScreen ? _busy?.isRecording() : _busy?.read()) ?? false;

  /// The break on screen now fills it.
  bool _fullScreen = false;

  @override
  bool get supportsFullScreenBreak => true;

  @override
  Future<void> start(DesktopActions actions, DesktopTexts texts) async {
    _actions = actions;
    _texts = texts;
    // Resolve the window now, while it is still the active one (also when
    // started hidden).
    _log('window found at start: ${_window != null}');
    if (!kReleaseMode) await _removeDevelopmentAutostart();

    await _notifications.initialize(
      settings: const InitializationSettings(
        windows: WindowsInitializationSettings(
          appName: _appName,
          appUserModelId: _appUserModelId,
          guid: _notificationGuid,
        ),
      ),
      onDidReceiveNotificationResponse: (response) =>
          response.actionId == _startAction
          ? actions.start()
          : actions.openWindow(),
    );

    final icon = tray.TrayIcon.create();
    if (icon == null) return;
    icon.icon = tray.ImageAsset.fromAsset('assets/tray_icon.png');
    icon.setTooltip(_appName);
    icon.setContextMenuTrigger(tray.ContextMenuTrigger.rightClicked);
    icon.addListener((event) {
      _log('tray event: ${event.runtimeType}');
      if (event is tray.TrayIconClickedEvent ||
          event is tray.TrayIconDoubleClickedEvent) {
        actions.openWindow();
      }
    });
    icon.setVisible(true);
    _trayIcon = icon;
    _buildMenu(TimerStatus.stopped);

    // The close button hides the window to the tray: the native runner
    // handles WM_CLOSE (windows/runner/flutter_window.cpp). Only "Quit" in
    // the tray menu ends the app.
  }

  void _buildMenu(TimerStatus status) {
    final icon = _trayIcon;
    final texts = _texts;
    final actions = _actions;
    if (icon == null || texts == null || actions == null) return;
    _menuStatus = status;

    final menu = tray.Menu.create();
    if (menu == null) return;
    void add(String label, void Function() onClick) {
      final item = tray.MenuItem.createWithLabelAndType(
        label,
        tray.MenuItemType.normal,
      );
      if (item == null) return;
      item.addListener((event) {
        if (event is tray.MenuItemClickedEvent) {
          _log('menu: $label');
          onClick();
        }
      });
      menu.addItem(item);
      _menuObjects.add(item);
    }

    add(texts.open, actions.openWindow);
    menu.addSeparator();
    switch (status) {
      case TimerStatus.stopped:
        add(texts.start, actions.start);
      case TimerStatus.running:
        add(texts.startBreak, actions.startBreakNow);
        add(texts.pause30min, () => actions.pause(const Duration(minutes: 30)));
        add(texts.pause1h, () => actions.pause(const Duration(hours: 1)));
        add(texts.stop, actions.stop);
      case TimerStatus.paused:
        add(texts.resume, actions.resume);
        add(texts.stop, actions.stop);
    }
    menu.addSeparator();
    add(texts.quit, _quit);
    icon.setContextMenu(menu);
    _menuObjects.add(menu);
  }

  @override
  void updateTexts(DesktopTexts texts) {
    _texts = texts;
    // Before the menu exists, [start] builds it with these texts.
    if (_menuStatus case final status?) _buildMenu(status);
  }

  @override
  void updateStatus({required String tooltip, required TimerStatus status}) {
    if (tooltip != _tooltip) {
      _tooltip = tooltip;
      _trayIcon?.setTooltip(tooltip);
    }
    if (status == _menuStatus) return;
    _buildMenu(status);
    // Its "Start" button would restart a countdown already running.
    // The icon exists once notifications are ready.
    if (_trayIcon != null && status != TimerStatus.stopped) {
      _notifications.cancel(id: _stoppedNotificationId);
    }
  }

  @override
  Future<void> notifyBreakOver({required String title, required String body}) =>
      _notifications.show(
        id: _breakOverNotificationId,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          windows: WindowsNotificationDetails(),
        ),
      );

  @override
  Future<void> notifyStopped({required String title, required String body}) =>
      _notifications.show(
        id: _stoppedNotificationId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          windows: WindowsNotificationDetails(
            actions: [
              if (_texts case final texts?)
                WindowsAction(content: texts.start, arguments: _startAction),
            ],
          ),
        ),
      );

  @override
  void showWindow() {
    final window = _window;
    _log('showWindow (window found: ${window != null})');
    if (window == null) return;
    if (window.isMinimized) window.restore();
    window.show();
    window.focus();
  }

  @override
  Future<void> breakStarted({
    required String title,
    required String body,
    bool notify = true,
    bool fullScreen = false,
  }) async {
    if (notify) {
      await _notifications.show(
        id: _breakNotificationId,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          windows: WindowsNotificationDetails(),
        ),
      );
    }
    showWindow();
    // While the break lasts the close button is disabled, so a break cannot
    // be dodged by hiding the window without skipping it.
    _window
      ?..isAlwaysOnTop = true
      ..isClosable = false;
    if (fullScreen) {
      _fullScreen = true;
      _window?.isFullScreen = true;
    }
  }

  @override
  Future<void> breakEnded() async {
    if (_fullScreen) {
      _window?.isFullScreen = false;
      _fullScreen = false;
    }
    _window
      ?..isAlwaysOnTop = false
      ..isClosable = true;
    await _notifications.cancel(id: _breakNotificationId);
  }

  @override
  void blinkCue(BlinkStep step) => _tones?.play(step);

  @override
  Future<bool> setStartWithSystem(bool enabled) async {
    if (!kReleaseMode) return true;
    final task = await setStartupTask(enabled: enabled);
    if (task != null) return task == enabled;
    if (!LaunchAtLogin.isSupported()) return false;
    final login = LaunchAtLogin.createWithIdAndDisplayName(
      _appUserModelId,
      _appName,
    );
    if (login == null) return false;
    try {
      // Enabling rewrites the entry, which keeps the path up to date if the
      // app was moved. `--hidden` starts it in the tray.
      login.setProgram(Platform.resolvedExecutable, const ['--hidden']);
      return enabled ? login.enable() : login.disable();
    } finally {
      login.dispose();
    }
  }

  /// Removes the "start with Windows" entry if it points to this development
  /// build. An entry for another .exe (an installed release) is left alone.
  Future<void> _removeDevelopmentAutostart() async {
    try {
      final query = await Process.run('reg', [
        'query',
        r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run',
        '/v',
        _appUserModelId,
      ]);
      if (query.exitCode != 0) return; // No entry.
      final entry = '${query.stdout}'.toLowerCase();
      if (!entry.contains(Platform.resolvedExecutable.toLowerCase())) return;
      final login = LaunchAtLogin.createWithIdAndDisplayName(
        _appUserModelId,
        _appName,
      );
      if (login == null) return;
      try {
        login.disable();
      } finally {
        login.dispose();
      }
      _log('removed the start-with-Windows entry of this development build');
    } on ProcessException catch (e) {
      _log('could not check the start-with-Windows entry: $e');
    }
  }

  /// Ends the app. Closing the window would only hide it (see WM_CLOSE in
  /// the runner), so the process exits after removing the tray icon.
  Future<void> _quit() async {
    await dispose();
    exit(0);
  }

  @override
  Future<void> dispose() async {
    _log('dispose');
    _trayIcon?.setVisible(false);
    _trayIcon?.dispose();
    _trayIcon = null;
  }
}
