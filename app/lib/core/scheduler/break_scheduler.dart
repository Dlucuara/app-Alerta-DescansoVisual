import '../models/active_hours.dart';
import '../models/break_kind.dart';
import '../models/break_rule.dart';
import '../models/break_settings.dart';
import 'scheduler_state.dart';

/// The next break the platform layer should announce.
final class ScheduledBreak {
  const ScheduledBreak({
    required this.kind,
    required this.at,
    required this.duration,
  });

  final BreakKind kind;
  final DateTime at;
  final Duration duration;

  @override
  bool operator ==(Object other) =>
      other is ScheduledBreak &&
      other.kind == kind &&
      other.at == at &&
      other.duration == duration;

  @override
  int get hashCode => Object.hash(kind, at, duration);

  @override
  String toString() => 'ScheduledBreak($kind at $at for $duration)';
}

/// The break after another one, as a delay from its end, so a device can
/// schedule it with the app closed. [repeat] is true only when every
/// following break is alike: no 20-20-20 breaks, no active hours and no
/// pause.
typedef FollowingBreak = ({
  Duration delay,
  BreakKind kind,
  Duration duration,
  bool repeat,
});

/// Decides when the next break happens. Pure: no clock, timers or I/O; the
/// caller passes the current time and keeps the returned state.
///
/// Rules:
/// - Intervals count from the end of the last break of that kind, or from the
///   start of the active hours window, whichever is later (RF-01, RF-07).
/// - An active break also restarts the micro break count.
/// - A micro break is dropped when an active break is due within
///   [BreakSettings.microSkipMargin] (RF-02).
/// - Snoozing postpones the break by [BreakSettings.snoozeDuration], at most
///   [BreakSettings.maxConsecutiveSnoozes] times in a row (RF-05).
/// - Pausing freezes the countdown; it continues where it stopped when the
///   pause ends or the user resumes (RF-06).
final class BreakScheduler {
  const BreakScheduler(this.settings);

  final BreakSettings settings;

  ActiveHours get _hours => settings.activeHours;

  /// The next break after [now], or `null` if none will fire (stopped, paused
  /// indefinitely, all rules disabled, or intervals longer than active hours).
  ScheduledBreak? nextBreak(SchedulerState state, DateTime now) {
    if (!state.running || state.pausedIndefinitely) return null;

    final pausedUntil = state.pausedUntil;
    var earliest = pausedUntil != null && pausedUntil.isAfter(now)
        ? pausedUntil
        : now;

    final snooze = state.snooze;
    if (snooze != null) {
      if (_hours.isAllDay || _hours.contains(snooze.until)) {
        return ScheduledBreak(
          kind: snooze.kind,
          at: _later(snooze.until, earliest),
          duration: _ruleFor(snooze.kind).duration,
        );
      }
      // Snoozed past the end of active hours: nothing until the next window.
      earliest = _later(snooze.until, earliest);
    }

    final active = settings.activeBreak;
    final micro = settings.microBreak;
    final activeAt = active.enabled
        ? _dueAt(active.interval, state.lastActiveBreakAt, earliest)
        : null;
    var microAt = micro.enabled
        ? _dueAt(micro.interval, state.lastMicroBreakAt, earliest)
        : null;

    if (activeAt != null &&
        microAt != null &&
        microAt.isAfter(activeAt.subtract(settings.microSkipMargin))) {
      microAt = null;
    }

    if (activeAt == null && microAt == null) return null;
    if (microAt != null && (activeAt == null || microAt.isBefore(activeAt))) {
      return ScheduledBreak(
        kind: BreakKind.micro,
        at: microAt,
        duration: micro.duration,
      );
    }
    return ScheduledBreak(
      kind: BreakKind.active,
      at: activeAt!,
      duration: active.duration,
    );
  }

  /// Marks a break of [kind] as started at [now], so the user's other devices
  /// show it too (ADR 0007). Its outcome clears it ([recordOutcome]).
  SchedulerState beginBreak(
    SchedulerState state,
    BreakKind kind,
    Duration duration,
    DateTime now,
  ) => SchedulerState(
    lastActiveBreakAt: state.lastActiveBreakAt,
    lastMicroBreakAt: state.lastMicroBreakAt,
    snooze: state.snooze,
    consecutiveSnoozes: state.consecutiveSnoozes,
    pausedAt: state.pausedAt,
    pausedUntil: state.pausedUntil,
    pausedIndefinitely: state.pausedIndefinitely,
    running: state.running,
    ongoingBreak: (kind: kind, startedAt: now, duration: duration),
  );

  /// The break in progress at [now], or `null` if there is none or it already
  /// ended.
  static OngoingBreak? ongoingAt(SchedulerState state, DateTime now) {
    final b = state.ongoingBreak;
    if (b == null) return null;
    return now.isBefore(b.startedAt.add(b.duration)) ? b : null;
  }

  /// The break after one of [kind] ending at [end], assuming it runs to its
  /// end; `null` if none follows.
  FollowingBreak? followUpAfter(
    SchedulerState state,
    BreakKind kind,
    DateTime end,
  ) {
    final after = recordOutcome(state, kind, BreakOutcome.completed, end);
    final next = nextBreak(after, end);
    if (next == null) return null;
    final delay = next.at.difference(end);
    return (
      delay: delay.isNegative ? Duration.zero : delay,
      kind: next.kind,
      duration: next.duration,
      repeat:
          next.kind == kind &&
          !settings.microBreak.enabled &&
          settings.activeHours.isAllDay &&
          after.pausedUntil == null,
    );
  }

  /// The break that [away] (time without keyboard or mouse input, ending
  /// at [now]) counts as: the active break if it lasted at least that
  /// break's duration, otherwise the micro break if it lasted at least that
  /// one's; `null` if neither, or if the countdown is stopped or paused, a
  /// break is in progress, or a break of that kind already ended while away
  /// (the break screen ran on its own, for example).
  ///
  /// With [phoneLinked] the time away may have been spent on the phone, so
  /// it only counts as a break that came due, and could run whole, while
  /// away: the phone blocked itself then, on the same schedule (FR-13).
  BreakKind? restFrom(
    SchedulerState state,
    Duration away,
    DateTime now, {
    bool phoneLinked = false,
  }) {
    if (!state.running || isPaused(state, now)) return null;
    if (ongoingAt(state, now) != null) return null;
    final since = now.subtract(away);
    if (phoneLinked) return _dueWithin(state, since, now);
    bool endedSince(DateTime? last) => last != null && last.isAfter(since);
    final active = settings.activeBreak;
    if (active.enabled && away >= active.duration) {
      return endedSince(state.lastActiveBreakAt) ? null : BreakKind.active;
    }
    final micro = settings.microBreak;
    if (micro.enabled &&
        away >= micro.duration &&
        !endedSince(state.lastMicroBreakAt)) {
      return BreakKind.micro;
    }
    return null;
  }

  /// The break that came due after [since] and could run whole by [now];
  /// the active one if there were several, `null` if none.
  BreakKind? _dueWithin(SchedulerState state, DateTime since, DateTime now) {
    BreakKind? found;
    var at = state;
    var from = since;
    while (true) {
      final due = nextBreak(at, from);
      if (due == null || !due.at.isAfter(since)) return found;
      final end = due.at.add(due.duration);
      if (end.isAfter(now)) return found;
      if (due.kind == BreakKind.active) return due.kind;
      found = due.kind;
      if (!settings.activeBreak.enabled) return found;
      at = recordOutcome(at, due.kind, BreakOutcome.completed, end);
      from = end;
    }
  }

  /// Whether the current break can still be snoozed.
  bool canSnooze(SchedulerState state) =>
      state.consecutiveSnoozes < settings.maxConsecutiveSnoozes;

  /// Records how a break of [kind] ended at [at] and returns the new state.
  ///
  /// Throws [StateError] when snoozing past the limit; check [canSnooze].
  SchedulerState recordOutcome(
    SchedulerState state,
    BreakKind kind,
    BreakOutcome outcome,
    DateTime at,
  ) {
    if (outcome == BreakOutcome.snoozed) {
      if (!canSnooze(state)) {
        throw StateError(
          'Snooze limit of ${settings.maxConsecutiveSnoozes} reached',
        );
      }
      return SchedulerState(
        lastActiveBreakAt: state.lastActiveBreakAt,
        lastMicroBreakAt: state.lastMicroBreakAt,
        snooze: (kind: kind, until: at.add(settings.snoozeDuration)),
        consecutiveSnoozes: state.consecutiveSnoozes + 1,
        pausedAt: state.pausedAt,
        pausedUntil: state.pausedUntil,
        pausedIndefinitely: state.pausedIndefinitely,
        running: state.running,
      );
    }
    final isActive = kind == BreakKind.active;
    return SchedulerState(
      lastActiveBreakAt: isActive ? at : state.lastActiveBreakAt,
      lastMicroBreakAt: at,
      pausedAt: state.pausedAt,
      pausedUntil: state.pausedUntil,
      pausedIndefinitely: state.pausedIndefinitely,
      running: state.running,
    );
  }

  /// Starts the countdown from [now]: the next breaks are a full interval
  /// away. Clears any pause or snooze.
  SchedulerState start(DateTime now) =>
      SchedulerState(lastActiveBreakAt: now, lastMicroBreakAt: now);

  /// Stops the countdown: no breaks until [start]. Clears any pause or
  /// snooze. [byInactivity] when nobody asked for it (ADR 0011).
  SchedulerState stop({bool byInactivity = false}) =>
      SchedulerState(running: false, stoppedByInactivity: byInactivity);

  /// Starts counting from [now] for each break kind whose last break is
  /// missing or older than the current active window, so opening the app or
  /// waking the device mid-morning does not fire a break right away.
  ///
  /// Call when the app starts and before showing a due break.
  SchedulerState catchUp(SchedulerState state, DateTime now) {
    if (!state.running) return state;
    DateTime fresh(DateTime? anchor) {
      if (_hours.isAllDay) return anchor ?? now;
      final windowStart = _hours.windowFor(now).start;
      if (anchor != null && !anchor.isBefore(windowStart)) return anchor;
      return _later(windowStart, now);
    }

    final active = fresh(state.lastActiveBreakAt);
    final micro = fresh(state.lastMicroBreakAt);
    if (active == state.lastActiveBreakAt && micro == state.lastMicroBreakAt) {
      return state;
    }
    return SchedulerState(
      lastActiveBreakAt: active,
      lastMicroBreakAt: micro,
      snooze: state.snooze,
      consecutiveSnoozes: state.consecutiveSnoozes,
      pausedAt: state.pausedAt,
      pausedUntil: state.pausedUntil,
      pausedIndefinitely: state.pausedIndefinitely,
      running: state.running,
      ongoingBreak: state.ongoingBreak,
    );
  }

  /// Restarts the count of [kind] from [now], for example when the user turns
  /// that break on.
  SchedulerState restartCount(
    SchedulerState state,
    BreakKind kind,
    DateTime now,
  ) {
    return SchedulerState(
      lastActiveBreakAt: kind == BreakKind.active
          ? now
          : state.lastActiveBreakAt,
      lastMicroBreakAt: kind == BreakKind.micro ? now : state.lastMicroBreakAt,
      snooze: state.snooze,
      consecutiveSnoozes: state.consecutiveSnoozes,
      pausedAt: state.pausedAt,
      pausedUntil: state.pausedUntil,
      pausedIndefinitely: state.pausedIndefinitely,
      running: state.running,
      stoppedByInactivity: state.stoppedByInactivity,
      ongoingBreak: state.ongoingBreak,
    );
  }

  /// Whether reminders are paused at [now].
  bool isPaused(SchedulerState state, DateTime now) =>
      state.pausedIndefinitely || (state.pausedUntil?.isAfter(now) ?? false);

  /// Pauses reminders for [duration] from [now], or until [resume] when
  /// [duration] is `null`. The countdown freezes: a timed pause moves the
  /// next breaks later by [duration]. Clears any pending snooze.
  SchedulerState pause(
    SchedulerState state,
    DateTime now, {
    Duration? duration,
  }) {
    final s = isPaused(state, now) ? resume(state, now) : state;
    final shift = duration ?? Duration.zero;
    return SchedulerState(
      lastActiveBreakAt: s.lastActiveBreakAt?.add(shift),
      lastMicroBreakAt: s.lastMicroBreakAt?.add(shift),
      pausedAt: now,
      pausedUntil: duration == null ? null : now.add(duration),
      pausedIndefinitely: duration == null,
      running: s.running,
    );
  }

  /// Resumes reminders at [now]. The countdown continues where it stopped:
  /// next breaks move later by the time actually spent paused.
  SchedulerState resume(SchedulerState state, DateTime now) {
    final pausedAt = state.pausedAt;
    final until = state.pausedUntil;
    var shift = Duration.zero;
    if (state.pausedIndefinitely && pausedAt != null) {
      shift = now.difference(pausedAt);
    } else if (until != null && until.isAfter(now)) {
      // Timed pause ended early: undo the part that did not happen.
      shift = -until.difference(now);
    }
    return SchedulerState(
      lastActiveBreakAt: state.lastActiveBreakAt?.add(shift),
      lastMicroBreakAt: state.lastMicroBreakAt?.add(shift),
      snooze: state.snooze,
      consecutiveSnoozes: state.consecutiveSnoozes,
      running: state.running,
    );
  }

  /// When a rule with [interval] is due, counting from [anchor], never before
  /// [earliest] and always inside active hours.
  DateTime? _dueAt(Duration interval, DateTime? anchor, DateTime earliest) {
    if (_hours.isAllDay) {
      final due = (anchor ?? earliest).add(interval);
      return _later(due, earliest);
    }
    var window = _hours.windowFor(earliest);
    final base = anchor == null || anchor.isBefore(window.start)
        ? window.start
        : anchor;
    final due = _later(base.add(interval), earliest);
    if (due.isBefore(window.end)) return due;

    // Not enough time left today: count from the start of the next window.
    window = _hours.windowFor(window.end);
    final nextDue = window.start.add(interval);
    return nextDue.isBefore(window.end) ? nextDue : null;
  }

  BreakRule _ruleFor(BreakKind kind) => switch (kind) {
    BreakKind.active => settings.activeBreak,
    BreakKind.micro => settings.microBreak,
  };

  static DateTime _later(DateTime a, DateTime b) => a.isAfter(b) ? a : b;
}
