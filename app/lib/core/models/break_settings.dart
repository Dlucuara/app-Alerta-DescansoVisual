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
  });

  /// Allowed active break interval (RF-01).
  static const minActiveInterval = Duration(minutes: 30);
  static const maxActiveInterval = Duration(minutes: 120);

  /// Allowed active break duration (RF-01).
  static const minActiveDuration = Duration(minutes: 1);
  static const maxActiveDuration = Duration(minutes: 15);

  final BreakRule activeBreak;
  final BreakRule microBreak;
  final ActiveHours activeHours;

  /// How long a snooze postpones a break (RF-05).
  final Duration snoozeDuration;

  /// How many times in a row a break can be snoozed (RF-05).
  final int maxConsecutiveSnoozes;

  /// A micro break is not shown if an active break is due within this margin.
  final Duration microSkipMargin;

  /// Whether the active break rule is inside the allowed ranges.
  bool get isValid =>
      activeBreak.interval >= minActiveInterval &&
      activeBreak.interval <= maxActiveInterval &&
      activeBreak.duration >= minActiveDuration &&
      activeBreak.duration <= maxActiveDuration &&
      microBreak.interval > Duration.zero &&
      microBreak.duration > Duration.zero &&
      snoozeDuration > Duration.zero &&
      maxConsecutiveSnoozes >= 0;

  BreakSettings copyWith({
    BreakRule? activeBreak,
    BreakRule? microBreak,
    ActiveHours? activeHours,
    Duration? snoozeDuration,
    int? maxConsecutiveSnoozes,
    Duration? microSkipMargin,
  }) {
    return BreakSettings(
      activeBreak: activeBreak ?? this.activeBreak,
      microBreak: microBreak ?? this.microBreak,
      activeHours: activeHours ?? this.activeHours,
      snoozeDuration: snoozeDuration ?? this.snoozeDuration,
      maxConsecutiveSnoozes:
          maxConsecutiveSnoozes ?? this.maxConsecutiveSnoozes,
      microSkipMargin: microSkipMargin ?? this.microSkipMargin,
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
      other.microSkipMargin == microSkipMargin;

  @override
  int get hashCode => Object.hash(
    activeBreak,
    microBreak,
    activeHours,
    snoozeDuration,
    maxConsecutiveSnoozes,
    microSkipMargin,
  );
}
