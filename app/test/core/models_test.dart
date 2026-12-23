import 'package:descansovisual/core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults match the product rules', () {
    const s = BreakSettings();
    expect(s.activeBreak.enabled, isTrue);
    expect(s.activeBreak.interval, const Duration(minutes: 60));
    expect(s.activeBreak.duration, const Duration(minutes: 5));
    expect(s.microBreak.enabled, isFalse);
    expect(s.microBreak.interval, const Duration(minutes: 20));
    expect(s.microBreak.duration, const Duration(seconds: 20));
    expect(s.activeHours, ActiveHours.defaults);
    expect(s.snoozeDuration, const Duration(minutes: 5));
    expect(s.maxConsecutiveSnoozes, 2);
    expect(s.isValid, isTrue);
  });

  test('isValid enforces RF-01 ranges', () {
    const s = BreakSettings();
    BreakSettings withActive({Duration? interval, Duration? duration}) =>
        s.copyWith(
          activeBreak: s.activeBreak.copyWith(
            interval: interval,
            duration: duration,
          ),
        );

    expect(withActive(interval: const Duration(minutes: 30)).isValid, isTrue);
    expect(withActive(interval: const Duration(minutes: 120)).isValid, isTrue);
    expect(withActive(interval: const Duration(minutes: 29)).isValid, isFalse);
    expect(withActive(interval: const Duration(minutes: 121)).isValid, isFalse);
    expect(withActive(duration: const Duration(minutes: 15)).isValid, isTrue);
    expect(withActive(duration: const Duration(seconds: 30)).isValid, isFalse);
    expect(withActive(duration: const Duration(minutes: 16)).isValid, isFalse);
  });

  test('isValid bounds the micro break, snooze and margin', () {
    const s = BreakSettings();
    BreakSettings withMicro({Duration? interval, Duration? duration}) =>
        s.copyWith(
          microBreak: s.microBreak.copyWith(
            interval: interval,
            duration: duration,
          ),
        );

    expect(withMicro(interval: const Duration(minutes: 5)).isValid, isTrue);
    expect(withMicro(interval: const Duration(minutes: 4)).isValid, isFalse);
    expect(withMicro(interval: const Duration(minutes: 121)).isValid, isFalse);
    expect(withMicro(duration: const Duration(seconds: 5)).isValid, isTrue);
    expect(withMicro(duration: const Duration(seconds: 4)).isValid, isFalse);
    expect(withMicro(duration: const Duration(minutes: 6)).isValid, isFalse);

    expect(s.copyWith(snoozeDuration: Duration.zero).isValid, isFalse);
    expect(
      s.copyWith(snoozeDuration: const Duration(minutes: 30)).isValid,
      isTrue,
    );
    expect(
      s.copyWith(snoozeDuration: const Duration(minutes: 31)).isValid,
      isFalse,
    );
    expect(s.copyWith(maxConsecutiveSnoozes: 10).isValid, isTrue);
    expect(s.copyWith(maxConsecutiveSnoozes: 11).isValid, isFalse);
    expect(s.copyWith(maxConsecutiveSnoozes: -1).isValid, isFalse);
    expect(s.copyWith(microSkipMargin: Duration.zero).isValid, isTrue);
    expect(
      s.copyWith(microSkipMargin: const Duration(minutes: 31)).isValid,
      isFalse,
    );
    expect(
      s.copyWith(microSkipMargin: const Duration(minutes: -1)).isValid,
      isFalse,
    );
  });

  test('a scheduler state is valid only if the app could have saved it', () {
    final at = DateTime(2026, 12, 22, 9);
    final far = at.add(const Duration(days: 2));
    SchedulerState breakOf(Duration duration, {DateTime? startedAt}) =>
        SchedulerState(
          ongoingBreak: (
            kind: BreakKind.active,
            startedAt: startedAt ?? at,
            duration: duration,
          ),
        );

    expect(const SchedulerState().isValidAt(at), isTrue);
    expect(breakOf(const Duration(minutes: 15)).isValidAt(at), isTrue);
    expect(breakOf(const Duration(minutes: 16)).isValidAt(at), isFalse);
    expect(breakOf(Duration.zero).isValidAt(at), isFalse);
    expect(breakOf(const Duration(minutes: -5)).isValidAt(at), isFalse);
    expect(
      breakOf(const Duration(minutes: 5), startedAt: far).isValidAt(at),
      isFalse,
    );
    expect(
      SchedulerState(
        pausedAt: at,
        pausedUntil: at.add(const Duration(hours: 1)),
      ).isValidAt(at),
      isTrue,
    );
    for (final s in [
      SchedulerState(lastActiveBreakAt: far),
      SchedulerState(lastMicroBreakAt: far),
      SchedulerState(pausedAt: far),
      SchedulerState(pausedUntil: far),
      SchedulerState(snooze: (kind: BreakKind.active, until: far)),
      const SchedulerState(consecutiveSnoozes: -1),
      const SchedulerState(consecutiveSnoozes: 11),
    ]) {
      expect(s.isValidAt(at), isFalse, reason: '$s');
    }
  });

  test('appearance defaults, copyWith and equality', () {
    const a = Appearance();
    expect(a.theme, ThemeChoice.system);
    expect(a.accent, AccentColor.teal);
    final b = a.copyWith(theme: ThemeChoice.dark, accent: AccentColor.red);
    expect(
      b,
      const Appearance(theme: ThemeChoice.dark, accent: AccentColor.red),
    );
    expect(b.hashCode, b.copyWith().hashCode);
    expect(b.toString(), contains('red'));
  });

  test('value equality and copyWith', () {
    const s = BreakSettings();
    final copy = s.copyWith(
      microBreak: s.microBreak.copyWith(enabled: true),
      snoozeDuration: const Duration(minutes: 10),
      maxConsecutiveSnoozes: 3,
      microSkipMargin: const Duration(minutes: 2),
      activeHours: const ActiveHours(start: DayTime(9, 0), end: DayTime(17, 0)),
    );
    expect(copy, isNot(s));
    expect(s.copyWith(), s);
    expect(s.copyWith().hashCode, s.hashCode);
    expect(BreakRule.defaultActive.toString(), contains('enabled: true'));

    final at = DateTime(2026, 12, 7, 10);
    final e = BreakEvent(
      kind: BreakKind.active,
      outcome: BreakOutcome.completed,
      at: at,
    );
    expect(
      e,
      BreakEvent(
        kind: BreakKind.active,
        outcome: BreakOutcome.completed,
        at: at,
      ),
    );
    expect(
      e.hashCode,
      BreakEvent(
        kind: BreakKind.active,
        outcome: BreakOutcome.completed,
        at: at,
      ).hashCode,
    );
    expect(e.toString(), contains('completed'));
  });
}
