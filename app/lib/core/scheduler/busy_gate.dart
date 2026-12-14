/// Decides whether a due break waits because the user is busy (a meeting, a
/// presentation, a full-screen video): while busy, and until they have been
/// free for [grace], so a break does not jump in at once or between slides.
final class BusyGate {
  BusyGate({this.grace = const Duration(seconds: 30)});

  final Duration grace;
  DateTime? _lastBusy;

  /// Feeds whether the user is busy at [now]. Returns whether a break waits.
  bool update({required bool busy, required DateTime now}) {
    if (busy) _lastBusy = now;
    final free = freeFor(now);
    return free != null && free < grace;
  }

  /// Time since the user was last busy, or `null` if they never were.
  /// Without input but busy (watching a video) they are not away, so the
  /// time away cannot be longer than this.
  Duration? freeFor(DateTime now) {
    final last = _lastBusy;
    if (last == null) return null;
    if (now.isBefore(last)) {
      // The clock was set back: start over.
      _lastBusy = null;
      return null;
    }
    return now.difference(last);
  }
}
