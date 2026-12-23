import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'sky.dart';

/// Sky when a break starts: the sun has just set, dim and calm.
const _dusk = Sky(
  top: Color(0xFF0B1426),
  middle: Color(0xFF17233F),
  horizon: Color(0xFF2E3157),
  sun: Color(0xFFFFE2B8),
  glow: 0.25,
);

/// Sky when the break ends: first light, the sun back at the horizon.
const _dawn = Sky(
  top: Color(0xFF22345C),
  middle: Color(0xFF5A5480),
  horizon: Color(0xFFF0B088),
  sun: Color(0xFFFFE2B8),
  glow: 0.8,
);

/// The sky [progress] (0 to 1) of the way through a break: night that
/// slowly turns into dawn. Text on it keeps WCAG AA contrast throughout.
Sky breakSky(double progress) =>
    Sky.lerp(_dusk, _dawn, Curves.easeIn.transform(progress.clamp(0.0, 1.0)));

/// The sky of the guided blinking: dusk with the eyes closed, first light
/// with them [open] (0 to 1).
Sky blinkSky(double open) => Sky.lerp(_dusk, _dawn, 0.75 * open);

/// Layout shared by the break screen (Windows) and the Android overlay: the
/// title, timer and tip over a sky that goes from dusk to dawn while the
/// break runs, and the actions on the dark ground below the horizon.
///
/// Home's sun sinks to the horizon when a break is due; here it rises again,
/// from its first edge to clear of the ground when the break ends.
class BreakScene extends StatelessWidget {
  const BreakScene({
    super.key,
    required this.title,
    required this.timer,
    required this.tip,
    required this.progress,
    required this.actions,
  });

  final String title;
  final Widget timer;
  final String tip;

  /// Elapsed share of the break, from 0 to 1.
  final double progress;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sky = breakSky(progress);
    return ColoredBox(
      color: theme.colorScheme.surfaceContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                // The text comes first; the sunrise takes the rest, up to
                // about a third of the sky.
                final height = box.maxHeight;
                final sunrise = math.min<double>(
                  height,
                  (height - 460).clamp(96.0, math.max(96.0, height * 0.36)),
                );
                return ColoredBox(
                  // Hides the sub-pixel seam between the two sky halves.
                  color: sky.middle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _text(theme, sky)),
                      SizedBox(
                        height: sunrise,
                        child: CustomPaint(
                          painter: SunrisePainter(sky: sky, progress: progress),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
              child: Center(child: actions),
            ),
          ),
        ],
      ),
    );
  }

  Widget _text(ThemeData theme, Sky sky) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [sky.top, sky.middle],
      ),
    ),
    child: SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, box) => Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 24, 32, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: skyText,
                  ),
                ),
                const SizedBox(height: 32),
                ConstrainedBox(
                  // Big enough to read from a step back; shrinks where the
                  // title and a two-line tip (200) need the room.
                  constraints: BoxConstraints(
                    maxWidth: 340,
                    maxHeight: (box.maxHeight - 200).clamp(140.0, 300.0),
                  ),
                  child: timer,
                ),
                const SizedBox(height: 32),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Text(
                    tip,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: skySubtext(sky),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Paints the lower sky and the sun coming up over the ground at the bottom
/// edge: its first edge shows at [progress] 0, all of it at 1.
class SunrisePainter extends CustomPainter {
  SunrisePainter({required this.sky, required double progress})
    : progress = progress.clamp(0.0, 1.0);

  final Sky sky;
  final double progress;

  /// The sun in a zone of [size].
  static Rect sunIn(Size size, double progress) {
    final r = math.min(96.0, size.height * 0.24);
    return Rect.fromCircle(
      center: Offset(size.width / 2, size.height + r * (0.8 - 2.15 * progress)),
      radius: r,
    );
  }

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

    final sun = sunIn(size, progress);
    final r = sun.width / 2;
    canvas.save();
    // Nothing shows below the horizon; the glow stays in this zone too, so
    // it never lightens the sky behind the text.
    canvas.clipRect(rect);
    final glow = Rect.fromCircle(center: sun.center, radius: r * 2.6);
    canvas.drawCircle(
      glow.center,
      glow.width / 2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            sky.sun.withValues(alpha: 0.45 * sky.glow),
            sky.sun.withValues(alpha: 0),
          ],
        ).createShader(glow),
    );
    canvas.drawCircle(sun.center, r, Paint()..color = sky.sun);
    canvas.restore();
  }

  @override
  bool shouldRepaint(SunrisePainter old) =>
      old.sky != sky || old.progress != progress;
}
