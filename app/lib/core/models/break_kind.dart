/// The two kinds of break the app schedules.
enum BreakKind {
  /// Active break: stand up, move, look away (default every 60 min for 5 min).
  active,

  /// 20-20-20 micro break (default every 20 min for 20 s, off by default).
  micro,
}

/// How a break ended, as stored in the history.
enum BreakOutcome {
  /// The countdown finished.
  completed,

  /// Postponed by the snooze duration.
  snoozed,

  /// Dismissed without taking the break.
  skipped,

  /// Ended early with the emergency exit.
  interrupted,

  /// Not shown: the user was away from the computer (no keyboard or mouse
  /// input) for at least the break's duration, which counts as the break.
  away;

  /// Whether the eyes actually rested: a finished break or time away.
  bool get rested => this == completed || this == away;
}
