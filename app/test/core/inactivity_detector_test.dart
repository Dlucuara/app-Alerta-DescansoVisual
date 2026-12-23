import 'package:descansovisual/core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 12, 7, 9);
  const allDay = ActiveHours.defaults;
  late InactivityDetector detector;

  bool at(
    Duration sinceStart, {
    Duration? idle,
    bool counting = true,
    ActiveHours hours = allDay,
  }) => detector.update(
    idle: idle ?? sinceStart,
    now: t0.add(sinceStart),
    counting: counting,
    hours: hours,
  );

  setUp(() {
    detector = InactivityDetector();
    at(Duration.zero);
  });

  test('stops at two hours without use, not before', () {
    expect(at(const Duration(hours: 1, minutes: 59)), isFalse);
    expect(at(const Duration(hours: 2)), isTrue);
  });

  test('any use starts the two hours again', () {
    // Used at 1:30.
    expect(
      at(
        const Duration(hours: 1, minutes: 40),
        idle: const Duration(minutes: 10),
      ),
      isFalse,
    );
    expect(
      at(const Duration(hours: 3), idle: const Duration(minutes: 90)),
      isFalse,
    );
    expect(
      at(const Duration(hours: 3, minutes: 30), idle: const Duration(hours: 2)),
      isTrue,
    );
  });

  test('a computer that slept counts, once, when the user wakes it', () {
    expect(at(const Duration(hours: 5), idle: Duration.zero), isTrue);
    expect(
      at(const Duration(hours: 5, seconds: 1), idle: Duration.zero),
      isFalse,
    );
  });

  test('a start on another device gives the whole time again', () {
    expect(at(const Duration(hours: 2), counting: false), isFalse);
    expect(at(const Duration(hours: 3), counting: false), isFalse);
    expect(at(const Duration(hours: 4)), isFalse);
    expect(at(const Duration(hours: 5)), isTrue);
  });

  test('time outside active hours does not count', () {
    const hours = ActiveHours(start: DayTime(9, 0), end: DayTime(18, 0));
    // Last used at 17:30; the computer stays on overnight.
    detector = InactivityDetector();
    const used = Duration(hours: 8, minutes: 30);
    at(used, idle: Duration.zero, hours: hours);
    for (final h in [10, 14, 23, 24, 25]) {
      final t = Duration(hours: h);
      expect(
        at(t, idle: t - used, hours: hours),
        isFalse,
        reason: '$h h',
      );
    }
    // 11:00 the next day: two hours into the new window.
    const t = Duration(hours: 26);
    expect(at(t, idle: t - used, hours: hours), isTrue);
  });

  test('a clock set back starts over', () {
    expect(at(const Duration(hours: -3), idle: Duration.zero), isFalse);
    expect(
      at(const Duration(hours: -2), idle: const Duration(hours: 1)),
      isFalse,
    );
  });
}
