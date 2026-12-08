/// How often and for how long one kind of break happens.
final class BreakRule {
  const BreakRule({
    required this.enabled,
    required this.interval,
    required this.duration,
  });

  /// Default active break: every 60 min for 5 min (RF-01).
  static const defaultActive = BreakRule(
    enabled: true,
    interval: Duration(minutes: 60),
    duration: Duration(minutes: 5),
  );

  /// Default 20-20-20 micro break: every 20 min for 20 s, off (RF-02).
  static const defaultMicro = BreakRule(
    enabled: false,
    interval: Duration(minutes: 20),
    duration: Duration(seconds: 20),
  );

  final bool enabled;

  /// Time between the end of one break and the start of the next.
  final Duration interval;

  /// Length of the break itself.
  final Duration duration;

  BreakRule copyWith({bool? enabled, Duration? interval, Duration? duration}) {
    return BreakRule(
      enabled: enabled ?? this.enabled,
      interval: interval ?? this.interval,
      duration: duration ?? this.duration,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BreakRule &&
      other.enabled == enabled &&
      other.interval == interval &&
      other.duration == duration;

  @override
  int get hashCode => Object.hash(enabled, interval, duration);

  @override
  String toString() =>
      'BreakRule(enabled: $enabled, interval: $interval, duration: $duration)';
}
