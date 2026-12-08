import 'package:descansovisual/core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DayTime', () {
    test('formats, compares and applies to a day', () {
      const t = DayTime(8, 5);
      expect(t.toString(), '08:05');
      expect(t.minutesSinceMidnight, 485);
      expect(t.compareTo(const DayTime(9, 0)), lessThan(0));
      expect(t, const DayTime(8, 5));
      expect(t.hashCode, const DayTime(8, 5).hashCode);
      expect(t.on(DateTime(2026, 12, 7, 23, 59)), DateTime(2026, 12, 7, 8, 5));
    });
  });

  group('ActiveHours (08:00–22:00)', () {
    const hours = ActiveHours(start: DayTime(8, 0), end: DayTime(22, 0));

    test('window containing a time inside hours', () {
      final w = hours.windowFor(DateTime(2026, 12, 7, 10));
      expect(w.start, DateTime(2026, 12, 7, 8));
      expect(w.end, DateTime(2026, 12, 7, 22));
      expect(hours.contains(DateTime(2026, 12, 7, 10)), isTrue);
    });

    test('next window before start and after end', () {
      expect(
        hours.windowFor(DateTime(2026, 12, 7, 6)).start,
        DateTime(2026, 12, 7, 8),
      );
      expect(
        hours.windowFor(DateTime(2026, 12, 7, 22)).start,
        DateTime(2026, 12, 8, 8),
      );
      expect(hours.contains(DateTime(2026, 12, 7, 6)), isFalse);
      expect(hours.contains(DateTime(2026, 12, 7, 22)), isFalse);
    });

    test('equality', () {
      expect(hours.copyWith(), hours);
      expect(hours.hashCode, hours.copyWith().hashCode);
      expect(hours, isNot(ActiveHours.defaults));
      expect(hours.toString(), 'ActiveHours(08:00–22:00)');
    });
  });

  group('ActiveHours crossing midnight (22:00–06:00)', () {
    const hours = ActiveHours(start: DayTime(22, 0), end: DayTime(6, 0));

    test('after midnight belongs to the window that started yesterday', () {
      final w = hours.windowFor(DateTime(2026, 12, 8, 3));
      expect(w.start, DateTime(2026, 12, 7, 22));
      expect(w.end, DateTime(2026, 12, 8, 6));
    });

    test('daytime is outside; next window starts tonight', () {
      final w = hours.windowFor(DateTime(2026, 12, 8, 10));
      expect(w.start, DateTime(2026, 12, 8, 22));
      expect(hours.contains(DateTime(2026, 12, 8, 10)), isFalse);
    });
  });

  test('the limit is off by default and then any time counts', () {
    const hours = ActiveHours.defaults;
    expect(hours.enabled, isFalse);
    expect(hours.isAllDay, isTrue);
    expect(hours.contains(DateTime(2026, 12, 7, 3)), isTrue);
    expect(hours.toString(), 'ActiveHours(08:00–22:00, off)');
    expect(hours.copyWith(enabled: true).isAllDay, isFalse);
  });

  test('equal start and end means all day', () {
    const hours = ActiveHours(start: DayTime(0, 0), end: DayTime(0, 0));
    expect(hours.isAllDay, isTrue);
    expect(hours.contains(DateTime(2026, 12, 7, 15)), isTrue);
  });
}
