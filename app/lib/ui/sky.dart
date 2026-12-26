import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Colors of the sky at one moment of the day, from the top of the screen
/// down to the horizon, plus the sun (or moon) that sinks toward it.
@immutable
class Sky {
  const Sky({
    required this.top,
    required this.middle,
    required this.horizon,
    required this.sun,
    required this.glow,
  });

  final Color top;

  /// Color where the text block ends. Text sits between [top] and [middle],
  /// so both keep at least 4.5:1 contrast with [skyText] and [skySubtext].
  final Color middle;
  final Color horizon;
  final Color sun;

  /// Strength of the light around the sun, 0 (moon) to 1 (sun).
  final double glow;

  static Sky lerp(Sky a, Sky b, double t) => Sky(
    top: Color.lerp(a.top, b.top, t)!,
    middle: Color.lerp(a.middle, b.middle, t)!,
    horizon: Color.lerp(a.horizon, b.horizon, t)!,
    sun: Color.lerp(a.sun, b.sun, t)!,
    glow: a.glow + (b.glow - a.glow) * t,
  );

  @override
  bool operator ==(Object other) =>
      other is Sky &&
      other.top == top &&
      other.middle == middle &&
      other.horizon == horizon &&
      other.sun == sun &&
      other.glow == glow;

  @override
  int get hashCode => Object.hash(top, middle, horizon, sun, glow);
}

/// Main text on the sky.
const skyText = Color(0xFFFBF7EF);

/// Secondary text on the sky, tinted from [sky] instead of gray.
Color skySubtext(Sky sky) => Color.lerp(skyText, sky.top, 0.10)!;

const _night = Sky(
  top: Color(0xFF0B1426),
  middle: Color(0xFF1C2B4B),
  horizon: Color(0xFF3A4A70),
  sun: Color(0xFFE6EAF3),
  glow: 0.15,
);
const _dawn = Sky(
  top: Color(0xFF22345C),
  middle: Color(0xFF5A5480),
  horizon: Color(0xFFF0B088),
  sun: Color(0xFFFFE2B8),
  glow: 0.8,
);
const _day = Sky(
  top: Color(0xFF1F5788),
  middle: Color(0xFF2A6394),
  horizon: Color(0xFFB9DCF0),
  sun: Color(0xFFFFF6DC),
  glow: 1,
);
const _dusk = Sky(
  top: Color(0xFF1D3557),
  middle: Color(0xFF3A6283),
  horizon: Color(0xFFF4D6A0),
  sun: Color(0xFFFFF1CF),
  glow: 1,
);

/// Keyframes by minute of the day; the sky blends between them.
const _keyframes = <(int, Sky)>[
  (0, _night),
  (5 * 60, _night),
  (6 * 60 + 30, _dawn),
  (9 * 60, _day),
  (16 * 60, _day),
  (18 * 60 + 30, _dusk),
  (20 * 60 + 30, _night),
  (24 * 60, _night),
];

/// The sky at the local time of [t].
Sky skyAt(DateTime t) {
  final minute = t.hour * 60 + t.minute + t.second / 60;
  for (var i = 1; i < _keyframes.length; i++) {
    final (end, b) = _keyframes[i];
    if (minute <= end) {
      final (start, a) = _keyframes[i - 1];
      return Sky.lerp(a, b, (minute - start) / (end - start));
    }
  }
  return _night;
}

/// Paints the lower sky, the sun and the hills it sets behind. [progress] goes from 0 (sun high, the
/// break is far) to 1 (sun touching the horizon at the bottom edge, the break
/// is due); above 1 the sun has set.
class SunPainter extends CustomPainter {
  SunPainter({required this.sky, required this.progress, this.dim = false});

  final Sky sky;
  final double progress;

  /// Paused: the sun stays put, faded.
  final bool dim;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [sky.middle, sky.horizon],
        ).createShader(rect),
    );

    final r = math.min(36.0, size.height * 0.22);
    final p = progress.clamp(0.0, 1.3);
    final center = Offset(
      size.width * (0.80 - 0.10 * p),
      (r * 1.4) + (size.height - r * 1.4) * p,
    );
    // Nothing shows below the horizon; the glow may reach above the zone.
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(-r * 4, -r * 4, size.width + r * 4, size.height),
    );
    final opacity = dim ? 0.55 : 1.0;
    if (sky.glow > 0) {
      canvas.drawCircle(
        center,
        r * 3.2,
        Paint()
          ..shader = RadialGradient(
            colors: [
              sky.sun.withValues(alpha: 0.45 * sky.glow * opacity),
              sky.sun.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: r * 3.2)),
      );
    }
    canvas.drawCircle(
      center,
      r,
      Paint()..color = sky.sun.withValues(alpha: opacity),
    );
    canvas.restore();
    _hills(canvas, size);
  }

  /// Soft hills on both sides, lower where the sun goes down. Their colors
  /// are the sky's own, as if seen through the air, so they follow the hour.
  void _hills(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rise = math.min(h * 0.26, 64.0);
    Path hill(double from, double to, List<(double, double)> points) {
      final path = Path()
        ..moveTo(w * from, h)
        ..lineTo(w * from, h - rise * points.first.$2);
      for (var i = 1; i < points.length; i++) {
        final (x0, y0) = points[i - 1];
        final (x1, y1) = points[i];
        final middle = w * (x0 + x1) / 2;
        path.cubicTo(
          middle,
          h - rise * y0,
          middle,
          h - rise * y1,
          w * x1,
          h - rise * y1,
        );
      }
      return path
        ..lineTo(w * to, h)
        ..close();
    }

    Paint air(double depth) =>
        Paint()..color = Color.lerp(sky.horizon, sky.middle, depth)!;
    canvas
      ..drawPath(hill(0.18, 0.62, const [(0.18, 0.62), (0.62, 0)]), air(0.32))
      ..drawPath(
        hill(0.6, 1, const [(0.6, 0), (0.86, 0.38), (1, 0.3)]),
        air(0.28),
      )
      ..drawPath(
        hill(0, 0.5, const [(0, 0.8), (0.12, 0.95), (0.5, 0)]),
        air(0.5),
      )
      ..drawPath(hill(0.8, 1, const [(0.8, 0), (1, 0.66)]), air(0.45));
  }

  @override
  bool shouldRepaint(SunPainter old) =>
      old.sky != sky || old.progress != progress || old.dim != dim;
}
