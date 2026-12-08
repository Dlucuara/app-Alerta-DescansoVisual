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
/// - Pausing stops reminders; counting restarts when the pause ends (RF-06).
final class BreakScheduler {
  const BreakScheduler(this.settings);

  final BreakSettings settings;

  ActiveHours get _hours => settings.activeHours;

  /// The next break after [now], or `null` if none will fire (paused
  /// indefinitely, all rules disabled, or intervals longer than active hours).
  ScheduledBreak? nextBreak(SchedulerState state, DateTime now) {
    if (state.pausedIndefinitely) return null;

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
        ? _dueAt(
            active.interval,
            _floor(state.lastActiveBreakAt, pausedUntil),
            earliest,
          )
        : null;
    var microAt = micro.enabled
        ? _dueAt(
            micro.interval,
            _floor(state.lastMicroBreakAt, pausedUntil),
            earliest,
          )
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
        pausedUntil: state.pausedUntil,
        pausedIndefinitely: state.pausedIndefinitely,
      );
    }
    final isActive = kind == BreakKind.active;
    return SchedulerState(
      lastActiveBreakAt: isActive ? at : state.lastActiveBreakAt,
      lastMicroBreakAt: at,
      pausedUntil: state.pausedUntil,
      pausedIndefinitely: state.pausedIndefinitely,
    );
  }

  /// Starts counting from [now] for each break kind whose last break is
  /// missing or older than the current active window, so opening the app or
  /// waking the device mid-morning does not fire a break right away.
  ///
  /// Call when the app starts and before showing a due break.
  SchedulerState catchUp(SchedulerState state, DateTime now) {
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
      pausedUntil: state.pausedUntil,
      pausedIndefinitely: state.pausedIndefinitely,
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
      pausedUntil: state.pausedUntil,
      pausedIndefinitely: state.pausedIndefinitely,
    );
  }

  /// Pauses reminders for [duration] from [now], or until [resume] when
  /// [duration] is `null`. Clears any pending snooze.
  SchedulerState pause(
    SchedulerState state,
    DateTime now, {
    Duration? duration,
  }) {
    return SchedulerState(
      lastActiveBreakAt: state.lastActiveBreakAt,
      lastMicroBreakAt: state.lastMicroBreakAt,
      pausedUntil: duration == null ? state.pausedUntil : now.add(duration),
      pausedIndefinitely: duration == null,
    );
  }

  /// Resumes reminders at [now]; intervals count from this moment.
  SchedulerState resume(SchedulerState state, DateTime now) {
    return SchedulerState(
      lastActiveBreakAt: state.lastActiveBreakAt,
      lastMicroBreakAt: state.lastMicroBreakAt,
      pausedUntil: now,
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

  static DateTime? _floor(DateTime? anchor, DateTime? floor) {
    if (anchor == null) return floor;
    if (floor == null) return anchor;
    return _later(anchor, floor);
  }

  static DateTime _later(DateTime a, DateTime b) => a.isAfter(b) ? a : b;
}
