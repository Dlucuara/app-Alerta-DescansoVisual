/// A wall-clock time of day (hour and minute), independent of Flutter.
final class DayTime implements Comparable<DayTime> {
  const DayTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  final int hour;
  final int minute;

  int get minutesSinceMidnight => hour * 60 + minute;

  /// This time on the calendar day of [day], in local time.
  DateTime on(DateTime day) =>
      DateTime(day.year, day.month, day.day, hour, minute);

  @override
  int compareTo(DayTime other) =>
      minutesSinceMidnight.compareTo(other.minutesSinceMidnight);

  @override
  bool operator ==(Object other) =>
      other is DayTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// One concrete active period, from [start] (inclusive) to [end] (exclusive).
typedef ActiveWindow = ({DateTime start, DateTime end});

/// Daily period in which reminders may fire (RF-07).
///
/// If [end] is earlier than or equal to [start], the period crosses midnight
/// (for example 22:00–06:00). If they are equal, it lasts 24 hours.
final class ActiveHours {
  const ActiveHours({required this.start, required this.end});

  /// Default active hours: 08:00–22:00.
  static const defaults = ActiveHours(
    start: DayTime(8, 0),
    end: DayTime(22, 0),
  );

  final DayTime start;
  final DayTime end;

  bool get isAllDay => start == end;

  bool get _crossesMidnight => end.compareTo(start) <= 0;

  /// The active window that contains [t], or the next one if [t] is outside
  /// active hours.
  ActiveWindow windowFor(DateTime t) {
    for (final dayOffset in const [-1, 0, 1]) {
      final day = DateTime(t.year, t.month, t.day + dayOffset);
      final windowStart = start.on(day);
      final windowEnd = end.on(
        _crossesMidnight ? DateTime(day.year, day.month, day.day + 1) : day,
      );
      if (t.isBefore(windowEnd) &&
          (dayOffset >= 0 || !t.isBefore(windowStart))) {
        return (start: windowStart, end: windowEnd);
      }
    }
    // Unreachable: the window starting tomorrow always ends after [t].
    throw StateError('No active window found for $t');
  }

  /// Whether [t] falls inside active hours.
  bool contains(DateTime t) => !t.isBefore(windowFor(t).start);

  @override
  bool operator ==(Object other) =>
      other is ActiveHours && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'ActiveHours($start–$end)';
}
