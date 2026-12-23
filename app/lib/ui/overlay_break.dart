import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import 'break_scene.dart';
import 'break_screen.dart';
import 'break_timer.dart';
import 'theme.dart';

/// What the Android break overlay shows, read from the arguments of the
/// `overlayMain` entry point (see `BreakSession.kt`).
final class OverlayBreakArgs {
  const OverlayBreakArgs({
    required this.kind,
    required this.endsAt,
    required this.duration,
    required this.timerStyle,
    required this.accent,
    this.language = AppLanguage.system,
  });

  /// Parses `[kind, endsAtMillis, durationMillis, timerStyle, accent,
  /// language]`.
  factory OverlayBreakArgs.parse(List<String> args) => OverlayBreakArgs(
    kind: BreakKind.values.byName(args[0]),
    endsAt: DateTime.fromMillisecondsSinceEpoch(int.parse(args[1])),
    duration: Duration(milliseconds: int.parse(args[2])),
    timerStyle: TimerStyle.values.byName(args[3]),
    accent: AccentColor.values.byName(args[4]),
    language: AppLanguage.values.byName(args[5]),
  );

  /// [OverlayBreakArgs.parse], or `null` when [args] are not ones the app
  /// passes (an unknown kind or a time out of range from a crafted push).
  static OverlayBreakArgs? tryParse(List<String> args) {
    try {
      return OverlayBreakArgs.parse(args);
    } on Object {
      return null;
    }
  }

  final BreakKind kind;
  final DateTime endsAt;
  final Duration duration;
  final TimerStyle timerStyle;
  final AccentColor accent;
  final AppLanguage language;
}

/// Root of the second Flutter engine that draws the break over other apps
/// on Android (FR-10, ADR 0009). Android ends the break; this only shows it
/// and offers the emergency exit (FR-11).
class OverlayBreakApp extends StatelessWidget {
  const OverlayBreakApp({
    super.key,
    required this.args,
    this.systemColor,
    this.now = DateTime.now,
    this.onEmergencyExit,
    this.onTimeUp,
    this.random,
  });

  final OverlayBreakArgs args;

  /// The device's color, for [AccentColor.system] (resolved before start).
  final Color? systemColor;
  final DateTime Function() now;

  /// Both default to telling Android through the overlay channel.
  final VoidCallback? onEmergencyExit;
  final VoidCallback? onTimeUp;

  /// Picks the tip; for tests.
  final Random? random;

  /// Tells Android about the break; see `BreakSession.kt`.
  static const channel = MethodChannel('descansovisual/overlay');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: localeOf(args.language),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(args.accent, Brightness.dark, system: systemColor),
      home: OverlayBreakScreen(
        args: args,
        now: now,
        onEmergencyExit:
            onEmergencyExit ?? () => channel.invokeMethod('emergencyExit'),
        onTimeUp: onTimeUp ?? () => channel.invokeMethod('timeUp'),
        random: random,
      ),
    );
  }
}

class OverlayBreakScreen extends StatefulWidget {
  const OverlayBreakScreen({
    super.key,
    required this.args,
    required this.now,
    required this.onEmergencyExit,
    required this.onTimeUp,
    this.random,
  });

  final OverlayBreakArgs args;
  final DateTime Function() now;
  final VoidCallback onEmergencyExit;

  /// Called once when the countdown reaches zero, in case the end alarm
  /// arrives late (no exact alarms).
  final VoidCallback onTimeUp;
  final Random? random;

  @override
  State<OverlayBreakScreen> createState() => _OverlayBreakScreenState();
}

class _OverlayBreakScreenState extends State<OverlayBreakScreen> {
  late final Timer _ticker;
  late final int _tipIndex;
  bool _timeUp = false;

  @override
  void initState() {
    super.initState();
    _tipIndex = (widget.random ?? Random()).nextInt(breakTipCount);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_timeUp && !widget.now().isBefore(widget.args.endsAt)) {
        _timeUp = true;
        widget.onTimeUp();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final args = widget.args;
    final left = args.endsAt.difference(widget.now());
    final remaining = left.isNegative ? Duration.zero : left;
    final total = args.duration.inMilliseconds;
    final progress = total == 0
        ? 1.0
        : (1 - remaining.inMilliseconds / total).clamp(0.0, 1.0);

    return PopScope(
      canPop: false,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          body: BreakScene(
            title: args.kind == BreakKind.active
                ? l10n.breakActiveTitle
                : l10n.breakMicroTitle,
            progress: progress,
            tip: breakTips(l10n)[_tipIndex],
            timer: BreakTimer(
              style: args.timerStyle,
              remaining: remaining,
              progress: progress,
            ),
            actions: HoldToExitButton(
              label: l10n.emergencyExitHold,
              semanticLabel: '${l10n.emergencyExit}. ${l10n.emergencyExitHint}',
              onExit: widget.onEmergencyExit,
            ),
          ),
        ),
      ),
    );
  }
}

/// The emergency exit (FR-11): it only fires after being held for
/// [holdFor]; letting go earlier resets it. One quiet line that fills up
/// while held, so the sunrise keeps the screen.
class HoldToExitButton extends StatefulWidget {
  const HoldToExitButton({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.onExit,
    this.holdFor = const Duration(seconds: 3),
  });

  final String label;

  /// What a screen reader says: what it is and how long to hold.
  final String semanticLabel;
  final VoidCallback onExit;
  final Duration holdFor;

  @override
  State<HoldToExitButton> createState() => _HoldToExitButtonState();
}

class _HoldToExitButtonState extends State<HoldToExitButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: widget.holdFor,
  )..addStatusListener(_onStatus);
  bool _done = false;

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_done) {
      _done = true;
      HapticFeedback.heavyImpact();
      widget.onExit();
    }
  }

  void _press() {
    if (_done) return;
    _hold.forward(from: 0);
  }

  void _release() {
    if (_done) return;
    _hold.reverse();
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      excludeSemantics: true,
      // Raw pointer events: the hold starts at once, with no tap delay.
      child: Listener(
        onPointerDown: (_) => _press(),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: ColoredBox(
            color: scheme.surfaceContainerHighest,
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _hold,
                    builder: (context, child) => FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: _hold.value,
                      child: child,
                    ),
                    child: ColoredBox(color: scheme.errorContainer),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 16,
                  ),
                  child: Text(
                    widget.label,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: scheme.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
