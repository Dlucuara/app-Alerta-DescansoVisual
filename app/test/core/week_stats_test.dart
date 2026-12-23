import 'package:descansovisual/core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Monday 14 to Sunday 20 December 2026.
  final start = DateTime(2026, 12, 14);
  final after = DateTime(2026, 12, 22, 12);

  BreakEvent e(
    int day,
    int hour, [
    BreakOutcome outcome = BreakOutcome.completed,
    BreakKind kind = BreakKind.active,
  ]) => BreakEvent(
    kind: kind,
    outcome: outcome,
    at: DateTime(2026, 12, day, hour, 5),
  );

  WeekStats week(List<BreakEvent> events, {DateTime? now}) =>
      WeekStats.from(events, start: start, now: now ?? after);

  test('done and away are rested, skipped and interrupted are lost', () {
    final w = week([
      e(14, 11, BreakOutcome.skipped),
      e(14, 9),
      e(16, 9, BreakOutcome.away),
      e(16, 10, BreakOutcome.interrupted),
      e(20, 23),
    ]);
    expect(w.count, (rested: 3, total: 5));
    expect(w.percent, 60);
    expect(w.days, hasLength(7));
    expect(w.days[0].count, (rested: 1, total: 2));
    expect(w.days[0].breaks.first.at.hour, 9);
    expect(w.days[6].count, (rested: 1, total: 1));
    expect(w.outcomes, {
      BreakOutcome.completed: 2,
      BreakOutcome.skipped: 1,
      BreakOutcome.interrupted: 1,
      BreakOutcome.away: 1,
    });
  });

  test('snoozes and 20-20-20 breaks are counted apart', () {
    final w = week([
      e(14, 9, BreakOutcome.snoozed),
      e(14, 10),
      e(14, 11, BreakOutcome.completed, BreakKind.micro),
      e(14, 12, BreakOutcome.skipped, BreakKind.micro),
      e(14, 13, BreakOutcome.snoozed, BreakKind.micro),
    ]);
    expect(w.count, (rested: 1, total: 1));
    expect(w.snoozes, 1);
    expect(w.micro, (rested: 1, total: 2));
  });

  test('an empty week has no percentage', () {
    final w = week([]);
    expect(w.percent, isNull);
    expect(w.previousPercent, isNull);
    expect(w.lostHour, isNull);
    // Breaks of other weeks do not count.
    expect(week([e(13, 9), e(21, 9)]).percent, isNull);
  });

  test('a past week is compared with the whole week before', () {
    final w = week([e(7, 9), e(13, 9, BreakOutcome.skipped), e(6, 9)]);
    expect(w.previousPercent, 50);
  });

  test('the current week is compared with the same days', () {
    // On Tuesday: Monday and Tuesday of the week before.
    final events = [
      e(7, 9),
      e(8, 23),
      e(9, 9, BreakOutcome.skipped),
      e(13, 9, BreakOutcome.skipped),
    ];
    final tuesday = DateTime(2026, 12, 15, 8);
    expect(week(events, now: tuesday).previousPercent, 100);
    expect(week(events).previousPercent, 50);
  });

  test('says when most breaks are lost', () {
    const lost = BreakOutcome.skipped;
    expect(week([e(14, 15, lost), e(15, 16, lost)]).lostHour, isNull);
    expect(
      week([e(14, 15, lost), e(15, 16, lost), e(16, 9, lost)]).lostHour,
      15,
    );
    // Spread out: no such hours.
    expect(
      week([e(14, 9, lost), e(15, 12, lost), e(16, 18, lost)]).lostHour,
      isNull,
    );
    expect(
      week([e(14, 23, lost), e(15, 23, lost), e(16, 23, lost)]).lostHour,
      22,
    );
  });
}
