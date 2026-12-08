import '../models/break_kind.dart';

/// A snoozed break and when it is due again.
typedef Snooze = ({BreakKind kind, DateTime until});

/// What the scheduler remembers between breaks. Immutable; the scheduler
/// returns a new state after each change.
final class SchedulerState {
  const SchedulerState({
    this.lastActiveBreakAt,
    this.lastMicroBreakAt,
    this.snooze,
    this.consecutiveSnoozes = 0,
    this.pausedUntil,
    this.pausedIndefinitely = false,
  });

  /// When the last active break ended (completed, skipped or interrupted).
  final DateTime? lastActiveBreakAt;

  /// When the last micro break ended. Active breaks also reset it.
  final DateTime? lastMicroBreakAt;

  /// The pending snoozed break, if any.
  final Snooze? snooze;

  /// Snoozes in a row for the current break (RF-05).
  final int consecutiveSnoozes;

  /// End of the last timed pause, or the moment reminders were resumed.
  /// Interval counting never starts before this moment (RF-06).
  final DateTime? pausedUntil;

  /// Reminders are paused until the user resumes them (RF-06).
  final bool pausedIndefinitely;

  @override
  bool operator ==(Object other) =>
      other is SchedulerState &&
      other.lastActiveBreakAt == lastActiveBreakAt &&
      other.lastMicroBreakAt == lastMicroBreakAt &&
      other.snooze == snooze &&
      other.consecutiveSnoozes == consecutiveSnoozes &&
      other.pausedUntil == pausedUntil &&
      other.pausedIndefinitely == pausedIndefinitely;

  @override
  int get hashCode => Object.hash(
    lastActiveBreakAt,
    lastMicroBreakAt,
    snooze,
    consecutiveSnoozes,
    pausedUntil,
    pausedIndefinitely,
  );

  @override
  String toString() =>
      'SchedulerState(lastActive: $lastActiveBreakAt, '
      'lastMicro: $lastMicroBreakAt, snooze: $snooze, '
      'consecutiveSnoozes: $consecutiveSnoozes, pausedUntil: $pausedUntil, '
      'pausedIndefinitely: $pausedIndefinitely)';
}
