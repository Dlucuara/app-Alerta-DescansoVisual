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

/// Layout shared by the break screen (Windows) and the Android overlay: the
/// title, timer and tip over a sky that goes from dusk to dawn while the
/// break runs, and the actions on the dark ground below the horizon.
///
/// Home's sun sinks to the horizon when a break is due; here it rises again.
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
    // Below the horizon at first, half risen at the end.
    final sun = 1.7 - 0.7 * progress.clamp(0.0, 1.0);
    return ColoredBox(
      color: theme.colorScheme.surfaceContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ColoredBox(
              // Hides the sub-pixel seam between the two halves of the sky.
              color: sky.middle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [sky.top, sky.middle],
                        ),
                      ),
                      child: SafeArea(
                        bottom: false,
                        child: Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(32, 24, 32, 8),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(color: skyText),
                                ),
                                const SizedBox(height: 32),
                                ConstrainedBox(
                                  // Big enough to read from a step back;
                                  // shrinks on narrow phones.
                                  constraints: const BoxConstraints(
                                    maxWidth: 340,
                                    maxHeight: 300,
                                  ),
                                  child: timer,
                                ),
                                const SizedBox(height: 32),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 360,
                                  ),
                                  child: Text(
                                    tip,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(color: skySubtext(sky)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 96,
                    child: CustomPaint(
                      painter: SunPainter(sky: sky, progress: sun),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Center(child: actions),
            ),
          ),
        ],
      ),
    );
  }
}
