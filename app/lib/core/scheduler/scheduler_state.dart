import '../models/break_kind.dart';
import '../models/break_settings.dart';

/// A snoozed break and when it is due again.
typedef Snooze = ({BreakKind kind, DateTime until});

/// A break in progress, shared so every device shows it (ADR 0007).
typedef OngoingBreak = ({
  BreakKind kind,
  DateTime startedAt,
  Duration duration,
});

/// What the scheduler remembers between breaks. Immutable; the scheduler
/// returns a new state after each change.
final class SchedulerState {
  const SchedulerState({
    this.lastActiveBreakAt,
    this.lastMicroBreakAt,
    this.snooze,
    this.consecutiveSnoozes = 0,
    this.pausedAt,
    this.pausedUntil,
    this.pausedIndefinitely = false,
    this.running = true,
    this.stoppedByInactivity = false,
    this.ongoingBreak,
  });

  /// When the last active break ended (completed, skipped or interrupted).
  final DateTime? lastActiveBreakAt;

  /// When the last micro break ended. Active breaks also reset it.
  final DateTime? lastMicroBreakAt;

  /// The pending snoozed break, if any.
  final Snooze? snooze;

  /// Snoozes in a row for the current break (RF-05).
  final int consecutiveSnoozes;

  /// When the current or last pause started (RF-06).
  final DateTime? pausedAt;

  /// End of a timed pause (RF-06). Last-break times are already shifted by
  /// the pause length, so the countdown continues where it stopped.
  final DateTime? pausedUntil;

  /// Reminders are paused until the user resumes them (RF-06).
  final bool pausedIndefinitely;

  /// Whether the countdown runs. The user starts it with "Start" and it keeps
  /// running, across app restarts, until "Stop". A stopped timer has no next
  /// break.
  final bool running;

  /// Whether the countdown stopped by itself because nobody used the
  /// computer (ADR 0011), so every device can say why.
  final bool stoppedByInactivity;

  /// The break showing now, set when it starts on any device and cleared by
  /// its outcome (and by start, stop, pause and resume). It may be past its
  /// end if no device recorded the outcome; see
  /// `BreakScheduler.ongoingAt`.
  final OngoingBreak? ongoingBreak;

  /// How far ahead of its change time (or of this device's clock) a synced
  /// time may be. Pauses last at most an hour; a day leaves room for clocks
  /// that differ.
  static const maxAhead = Duration(days: 1);

  /// Whether the app could have saved this state at [changedAt]: no time
  /// far in the future, and a break no longer than the settings allow.
  /// State from another device that is not is ignored.
  bool isValidAt(DateTime changedAt) {
    final limit = changedAt.add(maxAhead);
    final times = [
      lastActiveBreakAt,
      lastMicroBreakAt,
      snooze?.until,
      pausedAt,
      pausedUntil,
      ongoingBreak?.startedAt,
    ];
    final length = ongoingBreak?.duration;
    return times.every((t) => t == null || !t.isAfter(limit)) &&
        consecutiveSnoozes >= 0 &&
        consecutiveSnoozes <= BreakSettings.maxSnoozesInARow &&
        (length == null ||
            length > Duration.zero &&
                length <= BreakSettings.maxActiveDuration);
  }

  @override
  bool operator ==(Object other) =>
      other is SchedulerState &&
      other.lastActiveBreakAt == lastActiveBreakAt &&
      other.lastMicroBreakAt == lastMicroBreakAt &&
      other.snooze == snooze &&
      other.consecutiveSnoozes == consecutiveSnoozes &&
      other.pausedAt == pausedAt &&
      other.pausedUntil == pausedUntil &&
      other.pausedIndefinitely == pausedIndefinitely &&
      other.running == running &&
      other.stoppedByInactivity == stoppedByInactivity &&
      other.ongoingBreak == ongoingBreak;

  @override
  int get hashCode => Object.hash(
    lastActiveBreakAt,
    lastMicroBreakAt,
    snooze,
    consecutiveSnoozes,
    pausedAt,
    pausedUntil,
    pausedIndefinitely,
    running,
    stoppedByInactivity,
    ongoingBreak,
  );

  @override
  String toString() =>
      'SchedulerState(lastActive: $lastActiveBreakAt, '
      'lastMicro: $lastMicroBreakAt, snooze: $snooze, '
      'consecutiveSnoozes: $consecutiveSnoozes, pausedAt: $pausedAt, '
      'pausedUntil: $pausedUntil, '
      'pausedIndefinitely: $pausedIndefinitely, running: $running, '
      'stoppedByInactivity: $stoppedByInactivity, '
      'ongoing: $ongoingBreak)';
}
