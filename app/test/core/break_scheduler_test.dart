import 'package:descansovisual/core/core.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime t(int hour, [int minute = 0, int day = 7]) =>
    DateTime(2026, 12, day, hour, minute);

const min = Duration(minutes: 1);

void main() {
  // Most rules are tested with the 08:00–22:00 limit turned on.
  const defaults = BreakSettings(
    activeHours: ActiveHours(start: DayTime(8, 0), end: DayTime(22, 0)),
  );
  final withMicro = defaults.copyWith(
    microBreak: defaults.microBreak.copyWith(enabled: true),
  );
  const empty = SchedulerState();

  group('ongoing break (shared between devices)', () {
    const s = BreakScheduler(defaults);
    final started = SchedulerState(lastActiveBreakAt: t(9));

    test('begin marks it; the outcome clears it', () {
      final st = s.beginBreak(started, BreakKind.active, min * 5, t(10));
      expect(st.ongoingBreak, (
        kind: BreakKind.active,
        startedAt: t(10),
        duration: min * 5,
      ));
      expect(st.lastActiveBreakAt, t(9));
      expect(BreakScheduler.ongoingAt(st, t(10, 4)), isNotNull);
      expect(BreakScheduler.ongoingAt(st, t(10, 5)), isNull);
      expect(
        s
            .recordOutcome(
              st,
              BreakKind.active,
              BreakOutcome.completed,
              t(10, 5),
            )
            .ongoingBreak,
        isNull,
      );
      expect(
        s
            .recordOutcome(st, BreakKind.active, BreakOutcome.snoozed, t(10, 1))
            .ongoingBreak,
        isNull,
      );
    });

    test('pause, stop and start clear it; catch-up keeps it', () {
      final st = s.beginBreak(started, BreakKind.active, min * 5, t(10));
      expect(s.pause(st, t(10, 1), duration: min * 30).ongoingBreak, isNull);
      expect(s.stop().ongoingBreak, isNull);
      expect(s.start(t(10, 1)).ongoingBreak, isNull);
      expect(s.catchUp(st, t(10, 1)).ongoingBreak, st.ongoingBreak);
    });
  });

  group('away from the computer counts as a break', () {
    const s = BreakScheduler(defaults);
    final micro = BreakScheduler(withMicro);
    final running = SchedulerState(
      lastActiveBreakAt: t(9),
      lastMicroBreakAt: t(9),
    );

    test('as long as the active break: the active break', () {
      expect(s.restFrom(running, min * 5, t(9, 30)), BreakKind.active);
      expect(s.restFrom(running, min * 4, t(9, 30)), isNull);
      expect(micro.restFrom(running, min * 30, t(9, 40)), BreakKind.active);
    });

    test('shorter, with the 20-20-20 on: the micro break', () {
      const sec = Duration(seconds: 1);
      expect(micro.restFrom(running, sec * 20, t(9, 10)), BreakKind.micro);
      expect(micro.restFrom(running, sec * 19, t(9, 10)), isNull);
      expect(micro.restFrom(running, min * 4, t(9, 10)), BreakKind.micro);
    });

    test('not while stopped, paused or in a break', () {
      expect(s.restFrom(s.stop(), min * 10, t(10)), isNull);
      final paused = s.pause(running, t(9, 50), duration: min * 30);
      expect(s.restFrom(paused, min * 10, t(10)), isNull);
      final inBreak = s.beginBreak(
        running,
        BreakKind.active,
        min * 5,
        t(9, 58),
      );
      expect(s.restFrom(inBreak, min * 10, t(10)), isNull);
    });

    test('not twice: a break that ended while away already counts', () {
      // The break screen ran on its own at 10:00 while away since 9:50.
      final done = s.recordOutcome(
        running,
        BreakKind.active,
        BreakOutcome.completed,
        t(10, 5),
      );
      expect(s.restFrom(done, min * 20, t(10, 10)), isNull);
      expect(s.restFrom(done, min * 20, t(10, 30)), BreakKind.active);
    });

    group('with a phone linked, only a break due meanwhile', () {
      BreakKind? rest(
        BreakScheduler on,
        SchedulerState st,
        DateTime from,
        DateTime to,
      ) => on.restFrom(st, to.difference(from), to, phoneLinked: true);

      test('away before the break is due does not count', () {
        expect(rest(s, running, t(9, 20), t(9, 50)), isNull);
        expect(rest(micro, running, t(9), t(9, 15)), isNull);
      });

      test('the break has to fit in the time away', () {
        // Due at 10:00 for 5 min.
        expect(rest(s, running, t(9, 50), t(10, 4)), isNull);
        expect(rest(s, running, t(9, 50), t(10, 5)), BreakKind.active);
        expect(rest(s, running, t(9, 20), t(11)), BreakKind.active);
        // Due before leaving: the phone was not blocked while away.
        expect(rest(s, running, t(10, 1), t(10, 30)), isNull);
      });

      test('the active break wins over the 20-20-20 ones before it', () {
        expect(rest(micro, running, t(9, 10), t(9, 30)), BreakKind.micro);
        expect(rest(micro, running, t(9, 10), t(10, 3)), BreakKind.micro);
        expect(rest(micro, running, t(9, 10), t(10, 6)), BreakKind.active);
      });

      test('not twice when the phone already recorded it', () {
        final done = s.recordOutcome(
          running,
          BreakKind.active,
          BreakOutcome.completed,
          t(10, 5),
        );
        expect(rest(s, done, t(9, 50), t(10, 30)), isNull);
      });
    });

    test('recording it restarts the count from the return', () {
      final after = s.recordOutcome(
        running,
        BreakKind.active,
        BreakOutcome.away,
        t(9, 30),
      );
      expect(s.nextBreak(after, t(9, 30))!.at, t(10, 30));
    });
  });

  group('busy gate', () {
    test('waits while busy and for 30 s after', () {
      final g = BusyGate();
      final at = t(10);
      DateTime s(int seconds) => at.add(Duration(seconds: seconds));
      expect(g.update(busy: false, now: at), isFalse);
      expect(g.update(busy: true, now: s(1)), isTrue);
      expect(g.update(busy: false, now: s(30)), isTrue);
      expect(g.update(busy: false, now: s(31)), isFalse);
      expect(g.freeFor(s(61)), min);
    });

    test('a clock set back does not hold breaks', () {
      final g = BusyGate()..update(busy: true, now: t(10));
      expect(g.update(busy: false, now: t(9)), isFalse);
    });
  });

  group('away detector', () {
    test('reports the time away when input comes back', () {
      final d = AwayDetector();
      expect(d.update(Duration.zero), isNull);
      expect(d.update(min), isNull);
      expect(d.update(min * 6), isNull);
      expect(d.update(Duration.zero), min * 6);
      expect(d.update(const Duration(seconds: 1)), isNull);
    });
  });

  group('start and stop', () {
    final s = BreakScheduler(
      withMicro.copyWith(activeHours: ActiveHours.defaults),
    );
    const stopped = SchedulerState(running: false);

    test('a stopped timer has no next break and catch-up leaves it alone', () {
      expect(s.nextBreak(stopped, t(10)), isNull);
      expect(s.catchUp(stopped, t(10)), stopped);
      expect(s.stop(), stopped);
    });

    test('start counts a full interval from now, for every kind', () {
      final started = s.start(t(10, 7));
      expect(started.running, isTrue);
      expect(
        s.nextBreak(started, t(10, 7)),
        ScheduledBreak(
          kind: BreakKind.micro,
          at: t(10, 27),
          duration: min ~/ 3,
        ),
      );
      final afterMicro = s.recordOutcome(
        started,
        BreakKind.micro,
        BreakOutcome.completed,
        t(10, 27),
      );
      expect(afterMicro.running, isTrue);
    });

    test('stop clears a pause and a snooze; start begins from zero', () {
      var st = s.start(t(9));
      st = s.recordOutcome(st, BreakKind.micro, BreakOutcome.snoozed, t(9, 20));
      st = s.pause(st, t(9, 21), duration: const Duration(minutes: 30));
      expect(st.running, isTrue);
      st = s.stop();
      expect(st.snooze, isNull);
      expect(s.isPaused(st, t(9, 22)), isFalse);
      expect(s.start(t(11)).lastActiveBreakAt, t(11));
    });

    test('pause, resume and restart keep the timer running', () {
      final st = s.start(t(9));
      expect(s.pause(st, t(9, 5)).running, isTrue);
      expect(s.resume(s.pause(st, t(9, 5)), t(9, 6)).running, isTrue);
      expect(s.restartCount(st, BreakKind.micro, t(9, 7)).running, isTrue);
    });
  });

  group('active break (RF-01, RF-07)', () {
    const s = BreakScheduler(defaults);

    test('first break of the day is one interval after active hours start', () {
      expect(
        s.nextBreak(empty, t(6)),
        ScheduledBreak(kind: BreakKind.active, at: t(9), duration: min * 5),
      );
      expect(s.nextBreak(empty, t(8, 30))!.at, t(9));
    });

    test('counts from the end of the last break', () {
      final state = s.recordOutcome(
        empty,
        BreakKind.active,
        BreakOutcome.completed,
        t(9, 5),
      );
      expect(s.nextBreak(state, t(9, 10))!.at, t(10, 5));
    });

    test('skipped and interrupted breaks also restart the count', () {
      for (final outcome in [BreakOutcome.skipped, BreakOutcome.interrupted]) {
        final state = s.recordOutcome(empty, BreakKind.active, outcome, t(11));
        expect(s.nextBreak(state, t(11))!.at, t(12));
      }
    });

    test('an overdue break fires now', () {
      final state = s.recordOutcome(
        empty,
        BreakKind.active,
        BreakOutcome.completed,
        t(9),
      );
      expect(s.nextBreak(state, t(11, 30))!.at, t(11, 30));
    });

    test('a break from a previous day does not count', () {
      final state = s.recordOutcome(
        empty,
        BreakKind.active,
        BreakOutcome.completed,
        t(21, 30, 6),
      );
      expect(s.nextBreak(state, t(7))!.at, t(9));
    });

    test(
      'a break that would fall after active hours moves to the next day',
      () {
        final state = s.recordOutcome(
          empty,
          BreakKind.active,
          BreakOutcome.completed,
          t(21, 30),
        );
        expect(s.nextBreak(state, t(21, 31))!.at, t(9, 0, 8));
        expect(s.nextBreak(empty, t(23))!.at, t(9, 0, 8));
      },
    );

    test('interval longer than active hours never fires', () {
      final short = BreakScheduler(
        defaults.copyWith(
          activeHours: const ActiveHours(
            start: DayTime(8, 0),
            end: DayTime(8, 30),
          ),
        ),
      );
      expect(short.nextBreak(empty, t(7)), isNull);
    });

    test('all-day hours count from now when there is no previous break', () {
      final allDay = BreakScheduler(
        defaults.copyWith(
          activeHours: const ActiveHours(
            start: DayTime(0, 0),
            end: DayTime(0, 0),
          ),
        ),
      );
      expect(allDay.nextBreak(empty, t(23, 30))!.at, t(0, 30, 8));
      final state = allDay.recordOutcome(
        empty,
        BreakKind.active,
        BreakOutcome.completed,
        t(23),
      );
      expect(allDay.nextBreak(state, t(23, 10))!.at, t(0, 0, 8));
    });

    test('no rule enabled means no break', () {
      final off = BreakScheduler(
        defaults.copyWith(
          activeBreak: defaults.activeBreak.copyWith(enabled: false),
        ),
      );
      expect(off.nextBreak(empty, t(10)), isNull);
    });
  });

  group('micro break 20-20-20 (RF-02)', () {
    final s = BreakScheduler(withMicro);

    test('is off by default', () {
      expect(
        const BreakScheduler(defaults).nextBreak(empty, t(8))!.kind,
        BreakKind.active,
      );
    });

    test('fires every 20 minutes for 20 seconds when enabled', () {
      expect(
        s.nextBreak(empty, t(8)),
        ScheduledBreak(
          kind: BreakKind.micro,
          at: t(8, 20),
          duration: const Duration(seconds: 20),
        ),
      );
      final state = s.recordOutcome(
        empty,
        BreakKind.micro,
        BreakOutcome.completed,
        t(8, 20),
      );
      expect(s.nextBreak(state, t(8, 21))!.at, t(8, 40));
    });

    test('is dropped when an active break is due within 5 minutes', () {
      // Micro at 8:40 completed; next micro would be 9:00, same as active.
      final state = s.recordOutcome(
        empty,
        BreakKind.micro,
        BreakOutcome.completed,
        t(8, 40),
      );
      expect(s.nextBreak(state, t(8, 41))!.kind, BreakKind.active);

      // Micro at 8:37 → next would be 8:57, 3 min before active at 9:00.
      final close = s.recordOutcome(
        empty,
        BreakKind.micro,
        BreakOutcome.completed,
        t(8, 37),
      );
      expect(s.nextBreak(close, t(8, 38))!.kind, BreakKind.active);

      // Micro at 8:30 → next 8:50, 10 min before active: kept.
      final far = s.recordOutcome(
        empty,
        BreakKind.micro,
        BreakOutcome.completed,
        t(8, 30),
      );
      expect(s.nextBreak(far, t(8, 31))!.at, t(8, 50));
    });

    test('an active break restarts the micro count', () {
      final state = s.recordOutcome(
        empty,
        BreakKind.active,
        BreakOutcome.completed,
        t(9, 5),
      );
      expect(s.nextBreak(state, t(9, 6))!.at, t(9, 25));
    });

    test('a micro break does not restart the active count', () {
      var state = s.recordOutcome(
        empty,
        BreakKind.active,
        BreakOutcome.completed,
        t(9),
      );
      state = s.recordOutcome(
        state,
        BreakKind.micro,
        BreakOutcome.completed,
        t(9, 20),
      );
      expect(state.lastActiveBreakAt, t(9));
    });

    test('works alone when the active break is disabled', () {
      final onlyMicro = BreakScheduler(
        withMicro.copyWith(
          activeBreak: withMicro.activeBreak.copyWith(enabled: false),
        ),
      );
      expect(onlyMicro.nextBreak(empty, t(8))!.kind, BreakKind.micro);
    });
  });

  group('snooze (RF-05)', () {
    const s = BreakScheduler(defaults);

    test('postpones the break 5 minutes, at most twice in a row', () {
      var state = s.recordOutcome(
        empty,
        BreakKind.active,
        BreakOutcome.snoozed,
        t(9),
      );
      expect(s.nextBreak(state, t(9))!.at, t(9, 5));
      expect(s.canSnooze(state), isTrue);

      state = s.recordOutcome(
        state,
        BreakKind.active,
        BreakOutcome.snoozed,
        t(9, 5),
      );
      expect(
        s.nextBreak(state, t(9, 5)),
        ScheduledBreak(kind: BreakKind.active, at: t(9, 10), duration: min * 5),
      );
      expect(s.canSnooze(state), isFalse);
      expect(
        () => s.recordOutcome(
          state,
          BreakKind.active,
          BreakOutcome.snoozed,
          t(9, 10),
        ),
        throwsStateError,
      );
    });

    test('taking or skipping the break resets the snooze count', () {
      var state = s.recordOutcome(
        empty,
        BreakKind.active,
        BreakOutcome.snoozed,
        t(9),
      );
      state = s.recordOutcome(
        state,
        BreakKind.active,
        BreakOutcome.skipped,
        t(9, 5),
      );
      expect(state.consecutiveSnoozes, 0);
      expect(state.snooze, isNull);
      expect(s.nextBreak(state, t(9, 5))!.at, t(10, 5));
    });

    test('a snooze that lands outside active hours is ignored', () {
      final state = s.recordOutcome(
        empty,
        BreakKind.active,
        BreakOutcome.snoozed,
        t(21, 58),
      );
      expect(s.nextBreak(state, t(21, 59))!.at, t(9, 0, 8));
    });
  });

  group('pause (RF-06): the countdown freezes', () {
    const s = BreakScheduler(defaults);
    // Last break at 9:30, so the next one is due at 10:30.
    final base = SchedulerState(lastActiveBreakAt: t(9, 30));
    const hour = Duration(hours: 1);

    test('a timed pause moves the next break later by its length', () {
      final state = s.pause(base, t(10), duration: hour);
      expect(s.isPaused(state, t(10, 30)), isTrue);
      expect(s.nextBreak(state, t(10, 1))!.at, t(11, 30));
      // After the pause ends on its own: still 30 min left at 11:00.
      expect(s.isPaused(state, t(11)), isFalse);
      expect(s.nextBreak(state, t(11))!.at, t(11, 30));
    });

    test('an indefinite pause keeps the remaining time until resumed', () {
      var state = s.pause(base, t(10));
      expect(state.pausedIndefinitely, isTrue);
      expect(s.nextBreak(state, t(12)), isNull);

      state = s.resume(state, t(14));
      expect(state.pausedIndefinitely, isFalse);
      expect(s.isPaused(state, t(14)), isFalse);
      // 30 min were left when pausing at 10:00.
      expect(s.nextBreak(state, t(14))!.at, t(14, 30));
    });

    test('resuming a timed pause early only counts the time paused', () {
      var state = s.pause(base, t(10), duration: hour);
      state = s.resume(state, t(10, 20));
      expect(s.nextBreak(state, t(10, 20))!.at, t(10, 50));
    });

    test('pausing again while paused does not lose time', () {
      var state = s.pause(base, t(10), duration: hour);
      // At 10:15 switch to "until I resume": 15 min were paused so far.
      state = s.pause(state, t(10, 15));
      state = s.resume(state, t(10, 45));
      // 30 min left at 10:00, paused 45 min in total.
      expect(s.nextBreak(state, t(10, 45))!.at, t(11, 15));
    });

    test('pausing clears a pending snooze and keeps empty counts empty', () {
      var state = s.recordOutcome(
        empty,
        BreakKind.active,
        BreakOutcome.snoozed,
        t(9),
      );
      state = s.pause(state, t(9, 1), duration: const Duration(minutes: 30));
      expect(state.snooze, isNull);
      expect(state.lastActiveBreakAt, isNull);
      expect(s.nextBreak(state, t(9, 2))!.at, t(9, 31));
    });
  });

  group('without an active hours limit (default)', () {
    const s = BreakScheduler(BreakSettings());

    test('breaks fire every hour at any time of day', () {
      final state = s.catchUp(empty, t(21, 30));
      expect(s.nextBreak(state, t(21, 30))!.at, t(22, 30));
      final night = s.recordOutcome(
        state,
        BreakKind.active,
        BreakOutcome.completed,
        t(23, 30),
      );
      expect(s.nextBreak(night, t(23, 31))!.at, t(0, 30, 8));
    });

    test('a snooze late at night is kept', () {
      final state = s.recordOutcome(
        empty,
        BreakKind.active,
        BreakOutcome.snoozed,
        t(21, 58),
      );
      expect(s.nextBreak(state, t(21, 59))!.at, t(22, 3));
    });
  });

  group('catchUp and restartCount', () {
    final s = BreakScheduler(withMicro);

    test('opening the app mid-morning counts from now, not from 08:00', () {
      final state = s.catchUp(empty, t(10, 30));
      expect(state.lastActiveBreakAt, t(10, 30));
      expect(state.lastMicroBreakAt, t(10, 30));
      expect(s.nextBreak(state, t(10, 30))!.at, t(10, 50));
    });

    test('breaks from a previous day are replaced; today\'s are kept', () {
      final state = SchedulerState(
        lastActiveBreakAt: t(9, 30),
        lastMicroBreakAt: t(21, 0, 6),
      );
      final caught = s.catchUp(state, t(10));
      expect(caught.lastActiveBreakAt, t(9, 30));
      expect(caught.lastMicroBreakAt, t(10));
    });

    test('before active hours, counting starts when they start', () {
      expect(s.catchUp(empty, t(6)).lastActiveBreakAt, t(8));
    });

    test('returns the same state when nothing is stale', () {
      final state = SchedulerState(
        lastActiveBreakAt: t(9),
        lastMicroBreakAt: t(9),
      );
      expect(identical(s.catchUp(state, t(9, 10)), state), isTrue);
    });

    test('all-day hours only fill missing breaks', () {
      final allDay = BreakScheduler(
        withMicro.copyWith(
          activeHours: const ActiveHours(
            start: DayTime(0, 0),
            end: DayTime(0, 0),
          ),
        ),
      );
      final state = allDay.catchUp(
        SchedulerState(lastActiveBreakAt: t(1, 0, 1)),
        t(10),
      );
      expect(state.lastActiveBreakAt, t(1, 0, 1));
      expect(state.lastMicroBreakAt, t(10));
    });

    test('restartCount resets only the given kind', () {
      final state = SchedulerState(
        lastActiveBreakAt: t(9),
        lastMicroBreakAt: t(9),
      );
      final micro = s.restartCount(state, BreakKind.micro, t(11));
      expect(micro.lastActiveBreakAt, t(9));
      expect(micro.lastMicroBreakAt, t(11));
      final active = s.restartCount(state, BreakKind.active, t(11));
      expect(active.lastActiveBreakAt, t(11));
      expect(active.lastMicroBreakAt, t(9));
    });
  });

  test('SchedulerState and ScheduledBreak value equality', () {
    const a = SchedulerState(consecutiveSnoozes: 1);
    expect(a, const SchedulerState(consecutiveSnoozes: 1));
    expect(a.hashCode, const SchedulerState(consecutiveSnoozes: 1).hashCode);
    expect(a.toString(), contains('consecutiveSnoozes: 1'));
    final b = ScheduledBreak(kind: BreakKind.micro, at: t(8), duration: min);
    expect(
      b.hashCode,
      ScheduledBreak(kind: BreakKind.micro, at: t(8), duration: min).hashCode,
    );
    expect(b.toString(), contains('micro'));
  });
}
