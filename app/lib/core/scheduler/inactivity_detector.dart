import '../models/active_hours.dart';

/// Tells when nobody has used the computer for [limit], so a forgotten
/// countdown stops by itself (ADR 0011).
final class InactivityDetector {
  InactivityDetector({this.limit = const Duration(hours: 2)});

  final Duration limit;
  DateTime? _lastUse;

  /// Feeds the time without use ([idle]) at [now]; call often. Returns
  /// whether the countdown should stop.
  ///
  /// - Only time while it is [counting] matters: after "Start", here or on
  ///   another device, the user has the whole [limit] again.
  /// - The computer may have slept since the last call: that gap counts too,
  ///   although the input that woke it makes [idle] short.
  /// - Outside [hours] no break fires, so that time does not count: a night
  ///   does not stop a countdown limited to working hours.
  bool update({
    required Duration idle,
    required DateTime now,
    required bool counting,
    required ActiveHours hours,
  }) {
    final used = now.subtract(idle);
    final last = _lastUse;
    // Not counting, first call, or the clock was set back: start over.
    if (!counting || last == null || last.isAfter(now)) {
      _lastUse = now;
      return false;
    }
    final back = used.isAfter(last);
    if (back) _lastUse = used;
    final until = back ? used : now;
    var since = last;
    if (!hours.isAllDay) {
      final opened = hours.windowFor(until).start;
      if (opened.isAfter(since)) since = opened;
    }
    return until.difference(since) >= limit;
  }
}
