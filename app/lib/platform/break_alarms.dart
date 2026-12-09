/// Texts for a break alarm, already localized.
final class BreakAlarmTexts {
  const BreakAlarmTexts({
    required this.title,
    required this.body,
    required this.action,
    required this.channel,
  });

  /// Notification title, for example "Active break".
  final String title;
  final String body;

  /// Label of the button that opens the break.
  final String action;

  /// Name of the notification channel, shown in the system settings.
  final String channel;
}

/// System alarms that remind of the next break while the app is closed
/// (Android, ADR 0008). The app keeps one alarm: scheduling replaces it.
abstract interface class BreakAlarms {
  bool get isSupported;

  /// Asks for the notification permission if needed (Android 13+).
  Future<void> requestNotificationPermission();

  Future<void> schedule(DateTime at, BreakAlarmTexts texts);

  Future<void> cancel();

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
  Future<bool> canScheduleExact() async => true;

  @override
  Future<void> openExactAlarmSettings() async {}
}
