import 'dart:math' as math;

import '../models/break_event.dart';
import '../models/break_kind.dart';

/// Breaks where the eyes rested, out of the ones that came to an end.
typedef RestCount = ({int rested, int total});

/// One day of a week: its active breaks that ended, oldest first (snoozed
/// ones come back, so they are not listed).
final class DayStats {
  const DayStats({required this.day, required this.breaks});

  /// Local midnight.
  final DateTime day;
  final List<BreakEvent> breaks;

  RestCount get count => _count(breaks);
}

RestCount _count(Iterable<BreakEvent> breaks) => (
  rested: breaks.where((e) => e.outcome.rested).length,
  total: breaks.length,
);

int? _percent(RestCount c) =>
    c.total == 0 ? null : (100 * c.rested / c.total).round();

/// A week of breaks in numbers (FR-16). It rests on the active breaks: done
/// and away count as rested, skipped and interrupted as lost. Snoozes and
/// 20-20-20 breaks are counted apart.
final class WeekStats {
  WeekStats._({
    required this.days,
    required this.outcomes,
    required this.snoozes,
    required this.micro,
    required this.previousPercent,
    required this.lostHour,
  });

  /// The week that starts on the day [start], from [events], which must hold
  /// that week and the one before. In the week of [now] the comparison only
  /// takes the same days of the week before.
  factory WeekStats.from(
    Iterable<BreakEvent> events, {
    required DateTime start,
    required DateTime now,
  }) {
    // By calendar, not by hours: days with a clock change last 23 or 25.
    DateTime day(int i) => DateTime(start.year, start.month, start.day + i);
    List<BreakEvent> between(DateTime from, DateTime to) =>
        events.where((e) => !e.at.isBefore(from) && e.at.isBefore(to)).toList()
          ..sort((a, b) => a.at.compareTo(b.at));
    bool ended(BreakEvent e) => e.outcome != BreakOutcome.snoozed;
    bool active(BreakEvent e) => e.kind == BreakKind.active;

    final week = between(day(0), day(7));
    final breaks = week.where((e) => active(e) && ended(e)).toList();
    final elapsed = [
      for (var i = 0; i < 7; i++)
        if (!day(i).isAfter(now)) i,
    ].length;

    return WeekStats._(
      days: [
        for (var i = 0; i < 7; i++)
          DayStats(
            day: day(i),
            breaks: [
              for (final e in breaks)
                if (!e.at.isBefore(day(i)) && e.at.isBefore(day(i + 1))) e,
            ],
          ),
      ],
      outcomes: {
        for (final o in BreakOutcome.values)
          if (breaks.where((e) => e.outcome == o).length case final n
              when n > 0)
            o: n,
      },
      snoozes: week.where((e) => active(e) && !ended(e)).length,
      micro: _count(week.where((e) => !active(e) && ended(e))),
      previousPercent: _percent(
        _count(
          between(
            day(-7),
            day(elapsed - 7),
          ).where((e) => active(e) && ended(e)),
        ),
      ),
      lostHour: _lostHour(breaks.where((e) => !e.outcome.rested)),
    );
  }

  /// Seven days from the first day of the week.
  final List<DayStats> days;

  /// How many active breaks ended each way; only outcomes that happened.
  final Map<BreakOutcome, int> outcomes;

  /// Times an active break was snoozed.
  final int snoozes;

  final RestCount micro;

  /// [percent] of the week before; `null` without breaks then.
  final int? previousPercent;

  /// Start of the [lostSpan] hours in which more than half of the lost
  /// breaks fell; `null` with fewer than three lost or no such hours.
  final int? lostHour;
  static const lostSpan = 2;

  RestCount get count => _count(days.expand((d) => d.breaks));

  /// Share of active breaks rested, 0 to 100; `null` without any.
  int? get percent => _percent(count);

  static int? _lostHour(Iterable<BreakEvent> lost) {
    final hours = [for (final e in lost) e.at.hour];
    if (hours.length < 3) return null;
    var best = 0;
    int? at;
    const lastStart = 24 - lostSpan;
    final first = math.min(hours.reduce(math.min), lastStart);
    for (var h = first; h <= lastStart; h++) {
      final n = hours.where((x) => x >= h && x < h + lostSpan).length;
      if (n > best) (best, at) = (n, h);
    }
    return best * 2 > hours.length ? at : null;
  }
}
