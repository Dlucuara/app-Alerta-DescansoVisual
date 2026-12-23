import '../core/core.dart';

/// Localized texts Android shows outside the app (notifications and the
/// break overlay's notification). `%s` in a pattern is replaced natively by
/// a time formatted for the device.
final class BreakTexts {
  const BreakTexts({
    required this.activeTitle,
    required this.microTitle,
    required this.body,
    required this.action,
    required this.channel,
    required this.nextActive,
    required this.nextMicro,
    required this.atTimePattern,
    required this.countdownChannel,
    required this.endsAtPattern,
    required this.ongoingChannel,
    required this.breakOverTitle,
    required this.breakOverBody,
    required this.breakOverChannel,
  });

  /// Break notification: "Active break" / "20-20-20 break", its body and
  /// the button that opens it.
  final String activeTitle;
  final String microTitle;
  final String body;
  final String action;
  final String channel;

  /// Countdown notification until the next break: "Next active break",
  /// "at %s".
  final String nextActive;
  final String nextMicro;
  final String atTimePattern;
  final String countdownChannel;

  /// Notification while the overlay break runs: "Ends at %s".
  final String endsAtPattern;
  final String ongoingChannel;

  /// "Break over" notification (sound, shown on the lock screen).
  final String breakOverTitle;
  final String breakOverBody;
  final String breakOverChannel;

  Map<String, String> toMap() => {
    'activeTitle': activeTitle,
    'microTitle': microTitle,
    'body': body,
    'action': action,
    'channel': channel,
    'nextActive': nextActive,
    'nextMicro': nextMicro,
    'atTimePattern': atTimePattern,
    'countdownChannel': countdownChannel,
    'endsAtPattern': endsAtPattern,
    'ongoingChannel': ongoingChannel,
    'breakOverTitle': breakOverTitle,
    'breakOverBody': breakOverBody,
    'breakOverChannel': breakOverChannel,
  };
}

/// The break that follows when a break runs to its end, so Android can
/// schedule it without the app (ADR 0009).
final class FollowUp {
  const FollowUp({
    required this.delay,
    required this.kind,
    required this.duration,
    required this.repeat,
  });

  /// Time from the end of the break to the next one.
  final Duration delay;
  final BreakKind kind;
  final Duration duration;

  /// Whether the same follow-up applies after the next break too. True
  /// only when every break is alike (no 20-20-20, no schedule limit).
  final bool repeat;

  Map<String, Object> toMap() => {
    'delayMs': delay.inMilliseconds,
    'kind': kind.name,
    'durationMs': duration.inMilliseconds,
    'repeat': repeat,
  };
}

/// Everything Android needs to run a break on its own: what to show in
/// the overlay, the texts, and what comes next.
final class BreakPlan {
  const BreakPlan({
    required this.kind,
    required this.duration,
    required this.timerStyle,
    required this.accent,
    this.language = AppLanguage.system,
    required this.texts,
    this.waitWhileBusy = true,
    this.guidedBlink = false,
    this.blinkCues = true,
    this.followUp,
  });

  final BreakKind kind;
  final Duration duration;
  final TimerStyle timerStyle;
  final AccentColor accent;
  final AppLanguage language;
  final BreakTexts texts;

  /// Whether the break waits while [BreakAlarms.isBusy].
  final bool waitWhileBusy;

  /// Whether the break may start with guided blinking, and vibrate for it
  /// (FR-19).
  final bool guidedBlink;
  final bool blinkCues;
  final FollowUp? followUp;

  Map<String, Object?> toMap() => {
    'kind': kind.name,
    'durationMs': duration.inMilliseconds,
    'timerStyle': timerStyle.name,
    'accent': accent.name,
    'language': language.name,
    'texts': texts.toMap(),
    'waitWhileBusy': waitWhileBusy,
    'guidedBlink': guidedBlink,
    'blinkCues': blinkCues,
    'followUp': followUp?.toMap(),
  };
}

/// A break Android ran with the app closed or in the background; the app
/// records it in the history and the scheduler.
typedef BreakResult = ({BreakKind kind, BreakOutcome outcome, DateTime at});

/// System alarms and the break overlay on Android (ADR 0008, ADR 0009):
/// - the next break, with a countdown notification until then;
/// - the break itself: a full-screen overlay over other apps when allowed,
///   otherwise a notification that opens the app;
/// - the end of a break, with a notification that sounds.
abstract interface class BreakAlarms {
  bool get isSupported;

  /// Asks for the notification permission if needed (Android 13+).
  Future<void> requestNotificationPermission();

  /// Schedules the next break at [at] (replacing any) and shows the
  /// countdown.
  Future<void> schedule(DateTime at, BreakPlan plan);

  /// Cancels the next-break alarm and removes its notifications.
  Future<void> cancel();

  /// Starts the overlay break now. Returns false when the overlay is not
  /// allowed; the app then shows its own break screen. Starting while a
  /// break already runs keeps that break.
  Future<bool> startBreak(BreakPlan plan);

  /// Breaks that ended outside the app since the last call, oldest first.
  Future<List<BreakResult>> takeResults();

  /// Whether the break over other apps is on screen now.
  Future<bool> isBreakShowing();

  /// Whether the user should not be interrupted now: Do Not Disturb is on
  /// or there is a call. The next-break alarm checks it by itself.
  Future<bool> isBusy();

  /// The vibration of a step of the guided blinking (FR-19), for a break
  /// the app shows itself.
  Future<void> blinkCue(BlinkStep step);

  /// This device's push token (Firebase), or `null` when push is not set
  /// up (ADR 0007).
  Future<String?> pushToken();

  /// The account signed in on this device (`null` when signed out). Android
  /// follows only pushes sent by it.
  Future<void> setPushAccount(String? userId);

  /// Removes the break shown over other apps without recording anything:
  /// it ended on another device (ADR 0007).
  Future<void> endBreak();

  /// Called when a break ended outside the app while the app runs; call
  /// [takeResults] then.
  set onResults(void Function()? callback);

  /// Schedules the "break over" notification at [at], the end of a break
  /// shown by the app itself (no overlay).
  Future<void> scheduleBreakEnd(DateTime at, BreakTexts texts);

  /// The break ended early (skipped, snoozed): no "break over" notice.
  Future<void> cancelBreakEnd();

  /// Whether alarms fire on time. When false they may arrive late.
  Future<bool> canScheduleExact();

  /// Opens the system screen to allow "Alarms & reminders".
  Future<void> openExactAlarmSettings();

  /// Whether the break can cover other apps ("Display over other apps").
  Future<bool> canDrawOverlays();

  /// Opens the system screen to allow "Display over other apps".
  Future<void> openOverlaySettings();
}

/// Does nothing. For platforms without system alarms and for tests.
class NoopBreakAlarms implements BreakAlarms {
  const NoopBreakAlarms();

  @override
  bool get isSupported => false;

  @override
  Future<void> requestNotificationPermission() async {}

  @override
  Future<void> schedule(DateTime at, BreakPlan plan) async {}

  @override
  Future<void> cancel() async {}

  @override
  Future<bool> startBreak(BreakPlan plan) async => false;

  @override
  Future<List<BreakResult>> takeResults() async => const [];

  @override
  Future<void> endBreak() async {}

  @override
  Future<void> blinkCue(BlinkStep step) async {}

  @override
  Future<String?> pushToken() async => null;

  @override
  Future<void> setPushAccount(String? userId) async {}

  @override
  Future<bool> isBreakShowing() async => false;

  @override
  Future<bool> isBusy() async => false;

  @override
  set onResults(void Function()? callback) {}

  @override
  Future<void> scheduleBreakEnd(DateTime at, BreakTexts texts) async {}

  @override
  Future<void> cancelBreakEnd() async {}

  @override
  Future<bool> canScheduleExact() async => true;

  @override
  Future<void> openExactAlarmSettings() async {}

  @override
  Future<bool> canDrawOverlays() async => false;

  @override
  Future<void> openOverlaySettings() async {}
}
