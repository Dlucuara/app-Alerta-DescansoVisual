import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import 'sky.dart';

/// Paints the hours [from] to [to] of a day as a band of sky, with a mark at
/// the time of each break: filled when the eyes rested, a ring otherwise.
class DayBandPainter extends CustomPainter {
  DayBandPainter({
    required this.day,
    required this.events,
    this.now,
    this.from = 0,
    this.to = 24,
    this.markRadius = 7,
  });

  final DateTime day;
  final List<BreakEvent> events;

  /// Set on today, to mark the current time.
  final DateTime? now;
  final int from;
  final int to;
  final double markRadius;

  double _x(DateTime t, Size size) {
    // Clock time, also on days with a clock change.
    final hour = t.hour + t.minute / 60 + t.second / 3600;
    return size.width * (hour - from) / (to - from);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // The sky's middle tone, hour by hour; light marks keep their contrast.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            for (var h = from; h <= to; h++)
              skyAt(DateTime(day.year, day.month, day.day, h)).middle,
          ],
        ).createShader(rect),
    );

    final cy = size.height / 2;
    if (now case final now? when now.hour >= from && now.hour < to) {
      final margin = size.height * 0.16;
      canvas.drawLine(
        Offset(_x(now, size), margin),
        Offset(_x(now, size), size.height - margin),
        Paint()
          ..color = skyText.withValues(alpha: 0.5)
          ..strokeWidth = 2,
      );
    }
    // Breaks a few minutes apart would cover each other: move every other
    // one of a close run up and down.
    final sorted = [...events]..sort((a, b) => a.at.compareTo(b.at));
    double? lastX;
    var shift = 0;
    for (final e in sorted) {
      final x = _x(e.at, size);
      final close = lastX != null && x - lastX < markRadius * 2 + 1;
      shift = close ? shift + 1 : 0;
      lastX = x;
      final dy = size.height * 0.22;
      final c = Offset(x, cy + (shift == 0 ? 0 : (shift.isOdd ? -dy : dy)));
      if (e.outcome.rested) {
        canvas.drawCircle(c, markRadius, Paint()..color = skyText);
      } else {
        canvas.drawCircle(
          c,
          markRadius - 1,
          Paint()
            ..color = skyText
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(DayBandPainter old) =>
      old.day != day ||
      old.events != events ||
      old.now != now ||
      old.from != from ||
      old.to != to ||
      old.markRadius != markRadius;
}
