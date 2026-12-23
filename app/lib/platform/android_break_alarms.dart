import 'package:flutter/services.dart';

import '../core/core.dart';
import 'break_alarms.dart';

/// [BreakAlarms] backed by the Kotlin `BreakAlarms` (AlarmManager) and
/// `BreakSession` (overlay), through a method channel.
class AndroidBreakAlarms implements BreakAlarms {
  AndroidBreakAlarms() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'resultsReady') _onResults?.call();
    });
  }

  static const _channel = MethodChannel('descansovisual/alarms');

  void Function()? _onResults;

  @override
  bool get isSupported => true;

  @override
  set onResults(void Function()? callback) => _onResults = callback;

  @override
  Future<void> requestNotificationPermission() =>
      _channel.invokeMethod('requestNotificationPermission');

  @override
  Future<void> schedule(DateTime at, BreakPlan plan) => _channel.invokeMethod(
    'schedule',
    {'at': at.millisecondsSinceEpoch, 'plan': plan.toMap()},
  );

  @override
  Future<void> cancel() => _channel.invokeMethod('cancel');

  @override
  Future<bool> startBreak(BreakPlan plan) async =>
      await _channel.invokeMethod<bool>('startBreak', {'plan': plan.toMap()}) ??
      false;

  @override
  Future<void> endBreak() => _channel.invokeMethod('endBreak');

  @override
  Future<bool> isBreakShowing() async =>
      await _channel.invokeMethod<bool>('isBreakShowing') ?? false;

  @override
  Future<bool> isBusy() async =>
      await _channel.invokeMethod<bool>('isBusy') ?? false;

  @override
  Future<void> blinkCue(BlinkStep step) =>
      _channel.invokeMethod('blinkCue', {'step': step.name});

  @override
  Future<String?> pushToken() async {
    try {
      return await _channel.invokeMethod<String>('pushToken');
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> setPushAccount(String? userId) =>
      _channel.invokeMethod('setPushAccount', {'userId': userId});

  @override
  Future<List<BreakResult>> takeResults() async {
    final raw = await _channel.invokeListMethod<Map>('takeResults') ?? [];
    return [
      for (final r in raw)
        (
          kind: BreakKind.values.byName(r['kind'] as String),
          outcome: BreakOutcome.values.byName(r['outcome'] as String),
          at: DateTime.fromMillisecondsSinceEpoch((r['at'] as num).toInt()),
        ),
    ];
  }

  @override
  Future<void> scheduleBreakEnd(DateTime at, BreakTexts texts) =>
      _channel.invokeMethod('scheduleBreakEnd', {
        'at': at.millisecondsSinceEpoch,
        'texts': texts.toMap(),
      });

  @override
  Future<void> cancelBreakEnd() => _channel.invokeMethod('cancelBreakEnd');

  @override
  Future<bool> canScheduleExact() async =>
      await _channel.invokeMethod<bool>('canScheduleExact') ?? false;

  @override
  Future<void> openExactAlarmSettings() =>
      _channel.invokeMethod('openExactAlarmSettings');

  @override
  Future<bool> canDrawOverlays() async =>
      await _channel.invokeMethod<bool>('canDrawOverlays') ?? false;

  @override
  Future<void> openOverlaySettings() =>
      _channel.invokeMethod('openOverlaySettings');
}
