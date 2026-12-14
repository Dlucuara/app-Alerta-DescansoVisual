/// Follows the time since the last keyboard or mouse input and tells when
/// the user comes back after being away.
final class AwayDetector {
  Duration _idle = Duration.zero;

  /// Feeds the current time without input. Returns how long the user was
  /// away when they just came back (the idle time dropped), else `null`.
  Duration? update(Duration idle) {
    final before = _idle;
    _idle = idle;
    return idle < before ? before : null;
  }
}
