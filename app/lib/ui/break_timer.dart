import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import 'format.dart';

/// Font family of the 7-segment digits used by [TimerStyle.retro]
/// (DSEG7 Classic, SIL Open Font License, see assets/fonts).
const retroFontFamily = 'DSEG7Classic';

/// The break countdown, drawn in the user's [TimerStyle].
///
/// Each style is laid out at a fixed design size and scaled to fit, so the
/// same widget works on the break screen and as a small preview in Settings.
/// Colors come from the surrounding theme (the break screen is always dark).
class BreakTimer extends StatelessWidget {
  const BreakTimer({
    super.key,
    required this.style,
    required this.remaining,
    required this.progress,
  });

  final TimerStyle style;
  final Duration remaining;

  /// Elapsed share of the break, from 0 to 1.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final time = formatCountdown(remaining);
    final (Size size, Widget child) = switch (style) {
      TimerStyle.classic => (
        const Size.square(300),
        _Classic(time: time, progress: progress),
      ),
      TimerStyle.retro => (const Size(340, 170), _Retro(remaining: remaining)),
      TimerStyle.analog => (
        const Size.square(300),
        _Analog(time: time, progress: progress),
      ),
      TimerStyle.minimal => (
        const Size(340, 190),
        _Minimal(time: time, progress: progress),
      ),
    };
    return Semantics(
      label: time,
      excludeSemantics: true,
      child: FittedBox(
        child: SizedBox.fromSize(size: size, child: child),
      ),
    );
  }
}

const _tabular = [FontFeature.tabularFigures()];

/// Progress ring with the time inside.
class _Classic extends StatelessWidget {
  const _Classic({required this.time, required this.progress});

  final String time;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        CircularProgressIndicator(
          value: progress,
          strokeWidth: 12,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
        ),
        Center(
          child: Text(
            time,
            style: theme.textTheme.displayLarge?.copyWith(
              fontSize: 64,
              fontFeatures: _tabular,
            ),
          ),
        ),
      ],
    );
  }
}

/// Old digital clock: lit 7-segment digits over faint unlit ones, on a dark
/// LCD panel, with a soft glow in the accent color.
class _Retro extends StatelessWidget {
  const _Retro({required this.remaining});

  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Clock-like: always two digits for the minutes.
    final d = remaining.isNegative ? Duration.zero : remaining;
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final time = h > 0 ? '$h:$m:$s' : '$m:$s';
    final unlit = time.replaceAll(RegExp('[0-9]'), '8');
    const base = TextStyle(fontFamily: retroFontFamily, fontSize: 64);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          scheme.primary.withValues(alpha: 0.04),
          const Color(0xFF0A0C0B),
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant, width: 3),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: FittedBox(
          child: Stack(
            children: [
              Text(
                unlit,
                style: base.copyWith(
                  color: scheme.primary.withValues(alpha: 0.10),
                ),
              ),
              Text(
                time,
                style: base.copyWith(
                  color: scheme.primary,
                  shadows: [
                    Shadow(
                      color: scheme.primary.withValues(alpha: 0.7),
                      blurRadius: 14,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kitchen-timer dial: the colored wedge is the time left and shrinks back
/// to twelve o'clock. The time is written under the dial.
class _Analog extends StatelessWidget {
  const _Analog({required this.time, required this.progress});

  final String time;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: CustomPaint(
            size: Size.infinite,
            painter: _DialPainter(
              left: (1 - progress).clamp(0, 1).toDouble(),
              face: theme.colorScheme.surfaceContainerHigh,
              wedge: theme.colorScheme.primary,
              ticks: theme.colorScheme.onSurfaceVariant,
              knob: theme.colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          time,
          style: theme.textTheme.headlineLarge?.copyWith(
            fontFeatures: _tabular,
          ),
        ),
      ],
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.left,
    required this.face,
    required this.wedge,
    required this.ticks,
    required this.knob,
  });

  final double left;
  final Color face;
  final Color wedge;
  final Color ticks;
  final Color knob;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = min(size.width, size.height) / 2;
    canvas.drawCircle(center, r, Paint()..color = face);

    const top = -pi / 2;
    final sweep = 2 * pi * left;
    final rect = Rect.fromCircle(center: center, radius: r * 0.8);
    canvas.drawArc(rect, top, sweep, true, Paint()..color = wedge);

    final tick = Paint()
      ..color = ticks
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      final a = top + 2 * pi * i / 60;
      final dir = Offset(cos(a), sin(a));
      tick.strokeWidth = major ? r * 0.025 : r * 0.012;
      canvas.drawLine(
        center + dir * (r * (major ? 0.84 : 0.88)),
        center + dir * (r * 0.95),
        tick,
      );
    }

    // Hand at the edge of the wedge, then the center knob.
    final a = top + sweep;
    canvas.drawLine(
      center,
      center + Offset(cos(a), sin(a)) * (r * 0.8),
      Paint()
        ..color = knob
        ..strokeWidth = r * 0.03
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, r * 0.07, Paint()..color = knob);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.left != left ||
      old.face != face ||
      old.wedge != wedge ||
      old.ticks != ticks ||
      old.knob != knob;
}

/// Huge thin digits with a slim progress bar.
class _Minimal extends StatelessWidget {
  const _Minimal({required this.time, required this.progress});

  final String time;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: FittedBox(
            child: Text(
              time,
              style: theme.textTheme.displayLarge?.copyWith(
                fontSize: 120,
                fontWeight: FontWeight.w200,
                letterSpacing: -2,
                fontFeatures: _tabular,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}
