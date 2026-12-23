import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/sync/sync_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('settings round trip', () {
    const base = BreakSettings();
    final s = base.copyWith(
      activeBreak: base.activeBreak.copyWith(
        interval: const Duration(minutes: 45),
        duration: const Duration(minutes: 3),
      ),
      microBreak: base.microBreak.copyWith(enabled: true),
      activeHours: const ActiveHours(
        start: DayTime(22, 30),
        end: DayTime(6, 15),
        enabled: true,
      ),
      snoozeDuration: const Duration(minutes: 10),
      maxConsecutiveSnoozes: 1,
    );
    expect(settingsFromJson(settingsToJson(s)), s);
  });

  test('missing settings keys fall back to the defaults', () {
    expect(settingsFromJson({}), const BreakSettings());
    expect(
      settingsFromJson({'activeIntervalSeconds': 1800})!.activeBreak.interval,
      const Duration(minutes: 30),
    );
  });

  test('guided blinking settings round trip; on when missing', () {
    const s = BreakSettings(guidedBlink: false, blinkCues: false);
    expect(settingsFromJson(settingsToJson(s)), s);
    expect(settingsFromJson({})!.guidedBlink, isTrue);
  });

  test('settings outside the allowed ranges are rejected', () {
    expect(settingsFromJson({'activeIntervalSeconds': 60}), isNull);
  });

  test('scheduler state round trip, in local time', () {
    final s = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 11, 9, 5),
      lastMicroBreakAt: DateTime(2026, 12, 11, 9, 25),
      snooze: (kind: BreakKind.active, until: DateTime(2026, 12, 11, 10, 10)),
      consecutiveSnoozes: 1,
      pausedAt: DateTime(2026, 12, 11, 8),
      pausedUntil: DateTime(2026, 12, 11, 8, 30),
      running: true,
      ongoingBreak: (
        kind: BreakKind.active,
        startedAt: DateTime(2026, 12, 11, 10, 0, 3),
        duration: const Duration(minutes: 5),
      ),
    );
    final back = schedulerStateFromJson(schedulerStateToJson(s));
    expect(back, s);
    expect(back.lastActiveBreakAt!.isUtc, isFalse);
  });

  test('stopped and paused scheduler state round trip', () {
    const s = SchedulerState(pausedIndefinitely: true, running: false);
    expect(schedulerStateFromJson(schedulerStateToJson(s)), s);
    const inactive = SchedulerState(running: false, stoppedByInactivity: true);
    expect(schedulerStateFromJson(schedulerStateToJson(inactive)), inactive);
    expect(schedulerStateFromJson({}), const SchedulerState());
  });
}
