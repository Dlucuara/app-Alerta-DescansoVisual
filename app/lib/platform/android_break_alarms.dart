import 'package:flutter/services.dart';

import 'break_alarms.dart';

/// [BreakAlarms] backed by the Kotlin `BreakAlarms` (AlarmManager), through
/// a method channel.
class AndroidBreakAlarms implements BreakAlarms {
  const AndroidBreakAlarms();

  static const _channel = MethodChannel('descansovisual/alarms');

  @override
  bool get isSupported => true;

  @override
  Future<void> requestNotificationPermission() =>
      _channel.invokeMethod('requestNotificationPermission');

  @override
  Future<void> schedule(DateTime at, BreakAlarmTexts texts) =>
      _channel.invokeMethod('schedule', {
        'at': at.millisecondsSinceEpoch,
        'title': texts.title,
        'body': texts.body,
        'action': texts.action,
        'channel': texts.channel,
        'countdownTitle': texts.countdownTitle,
        'countdownBody': texts.countdownBody,
        'countdownChannel': texts.countdownChannel,
      });

  @override
  Future<void> cancel() => _channel.invokeMethod('cancel');

  @override
  Future<void> scheduleBreakEnd(DateTime at, BreakEndTexts texts) =>
      _channel.invokeMethod('scheduleBreakEnd', {
        'at': at.millisecondsSinceEpoch,
        'title': texts.title,
        'body': texts.body,
        'channel': texts.channel,
      });

  @override
  Future<void> cancelBreakEnd() => _channel.invokeMethod('cancelBreakEnd');

  @override
  Future<bool> canScheduleExact() async =>
      await _channel.invokeMethod<bool>('canScheduleExact') ?? false;

  @override
  Future<void> openExactAlarmSettings() =>
      _channel.invokeMethod('openExactAlarmSettings');
}
