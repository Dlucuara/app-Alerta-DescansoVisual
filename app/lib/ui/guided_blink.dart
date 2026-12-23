import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import 'break_scene.dart';
import 'sky.dart';

/// Guided blinking at the start of a break (FR-19): the sky closes and opens
/// like eyelids. The change of light can be noticed with the eyes closed,
/// and [onCue] sounds or vibrates at each step.
class GuidedBlink extends StatefulWidget {
  const GuidedBlink({
    super.key,
    required this.remaining,
    required this.progress,
    required this.cue,
    required this.onCue,
    required this.onDone,
    required this.actions,
  });

  /// Time left of the whole break, and its elapsed share (0 to 1).
  final Duration remaining;
  final double progress;

  final BlinkCue cue;
  final void Function(BlinkStep step) onCue;

  /// The exercise ended or was skipped; the break goes on.
  final VoidCallback onDone;

  /// The actions of the break itself.
  final Widget actions;

  @override
  State<GuidedBlink> createState() => _GuidedBlinkState();
}

class _GuidedBlinkState extends State<GuidedBlink>
    with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: BlinkGuide.length,
    // The rhythm stays the same with animations turned off.
    animationBehavior: AnimationBehavior.preserve,
  );
  BlinkStep _step = BlinkStep.prepare;

  @override
  void initState() {
    super.initState();
    _time
      ..addListener(_onTime)
      ..forward();
  }

  BlinkMoment get _now => BlinkGuide.at(BlinkGuide.length * _time.value);

  void _onTime() {
    final step = _now.step;
    if (step == _step) return;
    _step = step;
    if (step == BlinkStep.done) {
      widget.onDone();
    } else if (widget.cue != BlinkCue.none) {
      widget.onCue(step);
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return ColoredBox(
      color: theme.colorScheme.surfaceContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: AnimatedBuilder(
              animation: _time,
              builder: (context, _) {
                final now = _now;
                final preparing = now.step == BlinkStep.prepare;
                final closed = still
                    ? (now.closed > 0 && now.step != BlinkStep.open ? 1.0 : 0.0)
                    : now.closed;
                return CustomPaint(
                  painter: LidsPainter(
                    // Open eyes see more light than the dusk of the break.
                    sky: preparing
                        ? breakSky(widget.progress)
                        : blinkSky(1 - closed),
                    progress: widget.progress,
                    closed: closed,
                  ),
                  child: _text(l10n, theme, now),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(64, 56),
                      backgroundColor: theme.colorScheme.surfaceContainerHigh,
                    ),
                    onPressed: widget.onDone,
                    child: Text(l10n.blinkSkip),
                  ),
                  widget.actions,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _text(AppLocalizations l10n, ThemeData theme, BlinkMoment now) {
    final text = theme.textTheme;
    final word = switch (now.step) {
      BlinkStep.prepare => l10n.blinkPrepare,
      BlinkStep.close => l10n.blinkClose,
      BlinkStep.squeeze => l10n.blinkSqueeze,
      BlinkStep.open || BlinkStep.done => l10n.blinkOpen,
    };
    final seconds = (widget.remaining.inMilliseconds / 1000).ceil();
    final left = '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';
    final hint = switch (widget.cue) {
      BlinkCue.sound => l10n.blinkHintSound,
      BlinkCue.vibration => l10n.blinkHintVibration,
      BlinkCue.none => l10n.blinkHintScreen,
    };
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 16, 32, 16),
        child: Column(
          children: [
            Text(
              l10n.blinkTimeLeft(left),
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: skyText),
            ),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          word,
                          style: text.displayLarge?.copyWith(
                            color: skyText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 300),
                        child: Text(
                          now.repetition == 0
                              ? '${l10n.blinkIntro(BlinkGuide.repetitions)} '
                                    '$hint'
                              : l10n.blinkCount(
                                  now.repetition,
                                  BlinkGuide.repetitions,
                                ),
                          textAlign: TextAlign.center,
                          style: text.titleLarge?.copyWith(color: skyText),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Keeps the words above the sun.
            const SizedBox(height: 72),
          ],
        ),
      ),
    );
  }
}

/// The sky of the break with the sun at the horizon, behind two dark lids
/// that meet when [closed] is 1.
class LidsPainter extends CustomPainter {
  const LidsPainter({
    required this.sky,
    required this.progress,
    required this.closed,
  });

  static const lid = Color(0xFF050A14);

  final Sky sky;
  final double progress;
  final double closed;

  @override
  void paint(Canvas canvas, Size size) {
    final sunrise = math.min(size.height * 0.4, 260.0);
    final top = Rect.fromLTWH(0, 0, size.width, size.height - sunrise);
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = sky.middle)
      ..drawRect(
        top,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [sky.top, sky.middle],
          ).createShader(top),
      )
      ..save()
      ..translate(0, size.height - sunrise);
    SunrisePainter(
      sky: sky,
      progress: progress,
    ).paint(canvas, Size(size.width, sunrise));
    canvas.restore();
    if (closed <= 0) return;

    // Each lid is a curved edge that travels from outside to the middle;
    // closed, they overlap so nothing shows through.
    final curve = size.height * 0.12;
    final reach = (size.height / 2 + curve + 2) * closed;
    final paint = Paint()..color = lid;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(0, reach - curve)
          ..quadraticBezierTo(
            size.width / 2,
            reach + curve,
            size.width,
            reach - curve,
          )
          ..lineTo(size.width, 0)
          ..close(),
        paint,
      )
      ..drawPath(
        Path()
          ..moveTo(0, size.height)
          ..lineTo(0, size.height - reach + curve)
          ..quadraticBezierTo(
            size.width / 2,
            size.height - reach - curve,
            size.width,
            size.height - reach + curve,
          )
          ..lineTo(size.width, size.height)
          ..close(),
        paint,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(LidsPainter old) =>
      old.sky != sky || old.progress != progress || old.closed != closed;
}
