import 'active_hours.dart';
import 'break_rule.dart';

/// All user settings that drive the scheduler.
final class BreakSettings {
  const BreakSettings({
    this.activeBreak = BreakRule.defaultActive,
    this.microBreak = BreakRule.defaultMicro,
    this.activeHours = ActiveHours.defaults,
    this.snoozeDuration = const Duration(minutes: 5),
    this.maxConsecutiveSnoozes = 2,
    this.microSkipMargin = const Duration(minutes: 5),
    this.guidedBlink = true,
    this.blinkCues = true,
  });

  /// Allowed active break interval (RF-01).
  static const minActiveInterval = Duration(minutes: 30);
  static const maxActiveInterval = Duration(minutes: 120);

  /// Allowed active break duration (RF-01).
  static const minActiveDuration = Duration(minutes: 1);
  static const maxActiveDuration = Duration(minutes: 15);

  /// Allowed micro break interval and duration. Fixed in the UI (20-20-20);
  /// the ranges leave room to make them configurable.
  static const minMicroInterval = Duration(minutes: 5);
  static const maxMicroInterval = Duration(minutes: 120);
  static const minMicroDuration = Duration(seconds: 5);
  static const maxMicroDuration = Duration(minutes: 5);

  /// Allowed snooze length and snoozes in a row (RF-05).
  static const minSnooze = Duration(minutes: 1);
  static const maxSnooze = Duration(minutes: 30);
  static const maxSnoozesInARow = 10;

  /// Longest [microSkipMargin].
  static const maxMicroSkipMargin = Duration(minutes: 30);

  final BreakRule activeBreak;
  final BreakRule microBreak;
  final ActiveHours activeHours;

  /// How long a snooze postpones a break (RF-05).
  final Duration snoozeDuration;

  /// How many times in a row a break can be snoozed (RF-05).
  final int maxConsecutiveSnoozes;

  /// A micro break is not shown if an active break is due within this margin.
  final Duration microSkipMargin;

  /// Whether some active breaks start with guided blinking (FR-19), and
  /// whether it sounds or vibrates.
  final bool guidedBlink;
  final bool blinkCues;

  /// Whether every value is inside its allowed range. Settings from
  /// another device that are not are ignored.
  bool get isValid =>
      _within(activeBreak.interval, minActiveInterval, maxActiveInterval) &&
      _within(activeBreak.duration, minActiveDuration, maxActiveDuration) &&
      _within(microBreak.interval, minMicroInterval, maxMicroInterval) &&
      _within(microBreak.duration, minMicroDuration, maxMicroDuration) &&
      _within(snoozeDuration, minSnooze, maxSnooze) &&
      maxConsecutiveSnoozes >= 0 &&
      maxConsecutiveSnoozes <= maxSnoozesInARow &&
      _within(microSkipMargin, Duration.zero, maxMicroSkipMargin);

  static bool _within(Duration d, Duration min, Duration max) =>
      d >= min && d <= max;

  BreakSettings copyWith({
    BreakRule? activeBreak,
    BreakRule? microBreak,
    ActiveHours? activeHours,
    Duration? snoozeDuration,
    int? maxConsecutiveSnoozes,
    Duration? microSkipMargin,
    bool? guidedBlink,
    bool? blinkCues,
  }) {
    return BreakSettings(
      activeBreak: activeBreak ?? this.activeBreak,
      microBreak: microBreak ?? this.microBreak,
      activeHours: activeHours ?? this.activeHours,
      snoozeDuration: snoozeDuration ?? this.snoozeDuration,
      maxConsecutiveSnoozes:
          maxConsecutiveSnoozes ?? this.maxConsecutiveSnoozes,
      microSkipMargin: microSkipMargin ?? this.microSkipMargin,
      guidedBlink: guidedBlink ?? this.guidedBlink,
      blinkCues: blinkCues ?? this.blinkCues,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BreakSettings &&
      other.activeBreak == activeBreak &&
      other.microBreak == microBreak &&
      other.activeHours == activeHours &&
      other.snoozeDuration == snoozeDuration &&
      other.maxConsecutiveSnoozes == maxConsecutiveSnoozes &&
      other.microSkipMargin == microSkipMargin &&
      other.guidedBlink == guidedBlink &&
      other.blinkCues == blinkCues;

  @override
  int get hashCode => Object.hash(
    activeBreak,
    microBreak,
    activeHours,
    snoozeDuration,
    maxConsecutiveSnoozes,
    microSkipMargin,
    guidedBlink,
    blinkCues,
  );
}
