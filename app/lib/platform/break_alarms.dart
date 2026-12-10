/// Texts for the next-break alarm and the countdown shown until then,
/// already localized.
final class BreakAlarmTexts {
  const BreakAlarmTexts({
    required this.title,
    required this.body,
    required this.action,
    required this.channel,
    required this.countdownTitle,
    required this.countdownBody,
    required this.countdownChannel,
  });

  /// Notification title when the break is due, for example "Active break".
  final String title;
  final String body;

  /// Label of the button that opens the break.
  final String action;

  /// Name of the break notification channel, shown in system settings.
  final String channel;

  /// Countdown notification until the break, for example "Next active
  /// break" / "at 10:33". The system counts down the time itself.
  final String countdownTitle;
  final String countdownBody;
  final String countdownChannel;
}

/// Texts for the "break over" notification.
final class BreakEndTexts {
  const BreakEndTexts({
    required this.title,
    required this.body,
    required this.channel,
  });

  final String title;
  final String body;
  final String channel;
}

/// System alarms that keep reminding while the app is not in front
/// (Android, ADR 0008):
/// - the next break, with a countdown notification until then;
/// - the end of a running break, with a notification that sounds.
abstract interface class BreakAlarms {
  bool get isSupported;

  /// Asks for the notification permission if needed (Android 13+).
  Future<void> requestNotificationPermission();

  /// Schedules the next break (replacing any) and shows the countdown.
  Future<void> schedule(DateTime at, BreakAlarmTexts texts);

  /// Cancels the next-break alarm and removes its notifications.
  Future<void> cancel();

  /// Schedules the "break over" notification at [at], the end of the
  /// running break.
  Future<void> scheduleBreakEnd(DateTime at, BreakEndTexts texts);

  /// The break ended early (skipped, snoozed): no "break over" notice.
  Future<void> cancelBreakEnd();

  /// Whether alarms fire on time. When false they may arrive late.
  Future<bool> canScheduleExact();

  /// Opens the system screen to allow "Alarms & reminders".
  Future<void> openExactAlarmSettings();
}

/// Does nothing. For platforms without system alarms and for tests.
class NoopBreakAlarms implements BreakAlarms {
  const NoopBreakAlarms();

  @override
  bool get isSupported => false;

  @override
  Future<void> requestNotificationPermission() async {}

  @override
  Future<void> schedule(DateTime at, BreakAlarmTexts texts) async {}

  @override
  Future<void> cancel() async {}

  @override
  Future<void> scheduleBreakEnd(DateTime at, BreakEndTexts texts) async {}

  @override
  Future<void> cancelBreakEnd() async {}

  @override
  Future<bool> canScheduleExact() async => true;

  @override
  Future<void> openExactAlarmSettings() async {}
}
