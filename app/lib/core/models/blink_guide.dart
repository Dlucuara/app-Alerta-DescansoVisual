/// What the guided blinking asks for at a moment.
enum BlinkStep { prepare, close, squeeze, open, done }

/// How the guide is followed with the eyes closed.
enum BlinkCue { sound, vibration, none }

/// Where the exercise is: the step, the repetition (1 to
/// [BlinkGuide.repetitions], 0 while preparing) and how closed the eyes are
/// (0 open, 1 closed).
typedef BlinkMoment = ({BlinkStep step, int repetition, double closed});

/// Guided complete blinking at the start of an active break (FR-19): 15
/// close-squeeze-open cycles, up to three times a day, the routine that
/// worked best in the study in `docs/en/research.md`. The study does not
/// give the seconds of each step; two each are ours.
abstract final class BlinkGuide {
  static const repetitions = 15;
  static const maxPerDay = 3;
  static const minGap = Duration(hours: 3);

  static const prepare = Duration(seconds: 5);
  static const step = Duration(seconds: 2);
  static final Duration cycle = step * 3;
  static final Duration length = prepare + cycle * repetitions;

  /// Shorter breaks are not guided: the exercise would take most of them.
  static const minBreak = Duration(minutes: 3);

  /// How late the screen of a break may show and still count as whole.
  static const _late = Duration(seconds: 10);

  /// How long the lids take to close or open.
  static const _lid = Duration(milliseconds: 700);

  /// Whether a break of [duration] starting at [now] is guided, given when
  /// the exercise was [shown] before on this device.
  static bool isDue(
    Iterable<DateTime> shown,
    DateTime now, {
    required Duration duration,
  }) {
    if (duration + _late < minBreak) return false;
    // Times ahead of now come from a clock that was set back.
    final before = shown.where((t) => !t.isAfter(now));
    if (before.any((t) => now.difference(t) < minGap)) return false;
    bool today(DateTime t) =>
        t.year == now.year && t.month == now.month && t.day == now.day;
    return before.where(today).length < maxPerDay;
  }

  /// The exercise [elapsed] after its start.
  static BlinkMoment at(Duration elapsed) {
    if (elapsed < prepare) {
      return (step: BlinkStep.prepare, repetition: 0, closed: 0);
    }
    if (elapsed >= length) {
      return (step: BlinkStep.done, repetition: repetitions, closed: 0);
    }
    final t = (elapsed - prepare).inMicroseconds;
    final inCycle = t % cycle.inMicroseconds;
    final inStep = inCycle % step.inMicroseconds;
    final moved = _ease(inStep / _lid.inMicroseconds);
    final (which, closed) = switch (inCycle ~/ step.inMicroseconds) {
      0 => (BlinkStep.close, moved),
      1 => (BlinkStep.squeeze, 1.0),
      _ => (BlinkStep.open, 1 - moved),
    };
    return (
      step: which,
      repetition: t ~/ cycle.inMicroseconds + 1,
      closed: closed,
    );
  }

  static double _ease(double x) {
    final t = x.clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  /// The times to remember after showing it at [now]: enough for [isDue].
  static List<DateTime> remember(Iterable<DateTime> shown, DateTime now) => [
    ...shown
        .where(
          (t) => !t.isAfter(now) && now.difference(t) < const Duration(days: 1),
        )
        .toList()
        .reversed
        .take(maxPerDay - 1)
        .toList()
        .reversed,
    now,
  ];

  /// [shown] as text for storage: milliseconds separated by commas.
  static String encode(Iterable<DateTime> shown) =>
      shown.map((t) => t.millisecondsSinceEpoch).join(',');

  /// Reads [encode]d times, skipping anything else.
  static List<DateTime> decode(String text) => [
    for (final part in text.split(','))
      if (int.tryParse(part) case final ms? when ms.abs() <= 8640000000000000)
        DateTime.fromMillisecondsSinceEpoch(ms),
  ];
}
