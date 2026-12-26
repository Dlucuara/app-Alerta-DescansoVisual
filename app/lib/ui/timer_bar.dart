import 'package:material_ui/material_ui.dart';

import 'sky.dart';

/// How the countdown stands, for [TimerBar].
enum TimerBarState { running, paused, stopped }

/// The countdown as a bar in a pill, at the top of Home: it fills as the
/// break nears. Turquoise to yellow with a passing light while running, still
/// and amber when paused, empty and gray when stopped.
class TimerBar extends StatefulWidget {
  const TimerBar({
    super.key,
    required this.state,
    required this.progress,
    required this.label,
    required this.now,
  });

  static const turquoise = Color(0xFF7FDDD8);
  static const yellow = Color(0xFFFFE2A0);
  static const amber = Color(0xFFF2B452);
  static const gray = Color(0xFF9AA3B2);

  final TimerBarState state;

  /// Elapsed share of the countdown, 0 to 1.
  final double progress;

  /// The state in words, for the tooltip and screen readers.
  final String label;

  /// The time of Home's one-second tick, which starts the passing light.
  final DateTime now;

  @override
  State<TimerBar> createState() => _TimerBarState();
}

class _TimerBarState extends State<TimerBar>
    with SingleTickerProviderStateMixin {
  /// Seconds between passes of the light. It rests in between, so the app
  /// does not draw all the time.
  static const _every = 4;

  late final AnimationController _light = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didUpdateWidget(TimerBar old) {
    super.didUpdateWidget(old);
    if (widget.state != TimerBarState.running ||
        MediaQuery.disableAnimationsOf(context)) {
      _light.reset();
    } else if (widget.now.second != old.now.second &&
        widget.now.second % _every == 0) {
      _light.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final stopped = state == TimerBarState.stopped;
    final progress = stopped ? 0.0 : widget.progress.clamp(0.0, 1.0);
    return Tooltip(
      message: widget.label,
      excludeFromSemantics: true,
      child: Semantics(
        label: widget.label,
        value: stopped ? null : '${(progress * 100).round()} %',
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: skyText.withValues(alpha: 0.12),
            shape: StadiumBorder(
              side: BorderSide(color: skyText.withValues(alpha: 0.25)),
            ),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: progress),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => AnimatedBuilder(
              animation: _light,
              builder: (context, _) => CustomPaint(
                size: const Size(double.infinity, 14),
                painter: _BarPainter(
                  state: state,
                  progress: value,
                  light: _light.isAnimating ? _light.value : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.state,
    required this.progress,
    required this.light,
  });

  final TimerBarState state;
  final double progress;

  /// Where the light is, 0 to 1 along the fill, or `null` for none.
  final double? light;

  @override
  void paint(Canvas canvas, Size size) {
    final track = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    canvas.drawRRect(
      track,
      Paint()
        ..color = state == TimerBarState.stopped
            ? TimerBar.gray.withValues(alpha: 0.35)
            : skyText.withValues(alpha: 0.14),
    );
    if (progress <= 0) return;

    // At least a dot, so a countdown that just began does not look stopped.
    final fill = Rect.fromLTWH(
      0,
      0,
      size.height + (size.width - size.height) * progress,
      size.height,
    );
    final shape = RRect.fromRectAndRadius(fill, track.tlRadius);
    if (state == TimerBarState.paused) {
      canvas.drawRRect(shape, Paint()..color = TimerBar.amber);
      return;
    }
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = const LinearGradient(
          colors: [TimerBar.turquoise, TimerBar.yellow],
        ).createShader(fill),
    );
    final at = light;
    if (at == null) return;
    // A soft white band that crosses the fill from end to end.
    const half = 28.0;
    final x = -half + (fill.width + 2 * half) * at;
    final band = Rect.fromLTRB(x - half, 0, x + half, size.height);
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawRect(
        band,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.75),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(band),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.state != state || old.progress != progress || old.light != light;
}
