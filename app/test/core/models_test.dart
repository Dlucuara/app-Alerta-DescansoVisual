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
