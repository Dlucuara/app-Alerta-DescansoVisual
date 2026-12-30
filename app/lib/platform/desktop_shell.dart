import '../core/core.dart';

/// State of the countdown, which decides the tray menu.
enum TimerStatus { stopped, running, paused }

/// Localized texts the desktop shell shows outside the Flutter UI (tray menu,
/// notifications).
final class DesktopTexts {
  const DesktopTexts({
    required this.open,
    required this.startBreak,
    required this.pause30min,
    required this.pause1h,
    required this.resume,
    required this.start,
    required this.stop,
    required this.quit,
  });

  final String open;
  final String startBreak;
  final String pause30min;
  final String pause1h;
  final String resume;
  final String start;
  final String stop;
  final String quit;
}

/// What the user asked for from the tray or a notification.
abstract interface class DesktopActions {
  void openWindow();
  void startBreakNow();
  void pause(Duration duration);
  void resume();

  /// Starts the countdown from zero.
  void start();

  /// Stops the countdown until [start].
  void stop();
}

/// Operating-system integration around the window: tray icon, bringing the
/// window to the front, notifications and starting with the system.
///
/// [NoopDesktopShell] is used where there is no such integration (Android,
/// tests); Windows uses `WindowsShell`.
abstract interface class DesktopShell {
  /// Whether "start with the system" can be configured.
  bool get supportsStartWithSystem;

  /// Sets up the tray and notifications. Call once, after the first frame.
  Future<void> start(DesktopActions actions, DesktopTexts texts);

  /// The app's language changed: the menu follows.
  void updateTexts(DesktopTexts texts);

  /// Shows, restores and focuses the app window.
  void showWindow();

  /// Updates the tray tooltip and the menu for the countdown [status].
  void updateStatus({required String tooltip, required TimerStatus status});

  /// The break ended on time: tell the user (notification with sound).
  Future<void> notifyBreakOver({required String title, required String body});

  /// The countdown stopped by itself: tell the user, with a button to start
  /// it again.
  Future<void> notifyStopped({required String title, required String body});

  /// A break starts: notify and show the window in front of other windows.
  /// [notify] is false when the user started the break themselves. With
  /// [fullScreen] the window fills the monitor it is on until the break ends.
  Future<void> breakStarted({
    required String title,
    required String body,
    bool notify = true,
    bool fullScreen = false,
  });

  /// Whether a break can fill the screen here.
  bool get supportsFullScreenBreak;

  /// The break ended: the window goes back to its size and place, and no
  /// longer stays on top.
  Future<void> breakEnded();

  /// The sound of a step of the guided blinking (FR-19).
  void blinkCue(BlinkStep step);

  /// Whether it is now as asked. Windows refuses to turn it on in the Store
  /// package after the user turned it off in Windows itself.
  Future<bool> setStartWithSystem(bool enabled);

  /// Time since the last keyboard or mouse input, or `null` where it is not
  /// known (Android, tests).
  Duration? idleTime();

  /// Whether [isBusy] can tell anything here.
  bool get detectsBusy;

  /// Whether the user should not be interrupted now: an app in full screen,
  /// or one using the microphone or the camera.
  bool isBusy();

  /// Removes the tray icon. Call before the app exits.
  Future<void> dispose();
}

/// Does nothing. For platforms without desktop integration and for tests.
class NoopDesktopShell implements DesktopShell {
  const NoopDesktopShell();

  @override
  bool get supportsStartWithSystem => false;

  @override
  Future<void> start(DesktopActions actions, DesktopTexts texts) async {}

  @override
  void updateTexts(DesktopTexts texts) {}

  @override
  void showWindow() {}

  @override
  void updateStatus({required String tooltip, required TimerStatus status}) {}

  @override
  Future<void> notifyBreakOver({
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> notifyStopped({
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> breakStarted({
    required String title,
    required String body,
    bool notify = true,
    bool fullScreen = false,
  }) async {}

  @override
  bool get supportsFullScreenBreak => false;

  @override
  Future<void> breakEnded() async {}

  @override
  void blinkCue(BlinkStep step) {}

  @override
  Future<bool> setStartWithSystem(bool enabled) async => true;

  @override
  Duration? idleTime() => null;

  @override
  bool get detectsBusy => false;

  @override
  bool isBusy() => false;

  @override
  Future<void> dispose() async {}
}
