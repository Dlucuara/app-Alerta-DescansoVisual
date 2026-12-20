import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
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
  });

  /// Parses `[kind, endsAtMillis, durationMillis, timerStyle, accent]`.
  factory OverlayBreakArgs.parse(List<String> args) => OverlayBreakArgs(
    kind: BreakKind.values.byName(args[0]),
    endsAt: DateTime.fromMillisecondsSinceEpoch(int.parse(args[1])),
    duration: Duration(milliseconds: int.parse(args[2])),
    timerStyle: TimerStyle.values.byName(args[3]),
    accent: AccentColor.values.byName(args[4]),
  );

  final BreakKind kind;
  final DateTime endsAt;
  final Duration duration;
  final TimerStyle timerStyle;
  final AccentColor accent;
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
  });

  final OverlayBreakArgs args;

  /// The device's color, for [AccentColor.system] (resolved before start).
  final Color? systemColor;
  final DateTime Function() now;

  /// Both default to telling Android through the overlay channel.
  final VoidCallback? onEmergencyExit;
  final VoidCallback? onTimeUp;

  static const _channel = MethodChannel('descansovisual/overlay');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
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
            onEmergencyExit ?? () => _channel.invokeMethod('emergencyExit'),
        onTimeUp: onTimeUp ?? () => _channel.invokeMethod('timeUp'),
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
    final theme = Theme.of(context);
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
          backgroundColor: theme.colorScheme.surfaceContainerLowest,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      args.kind == BreakKind.active
                          ? l10n.breakActiveTitle
                          : l10n.breakMicroTitle,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 32),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 340,
                        maxHeight: 300,
                      ),
                      child: BreakTimer(
                        style: args.timerStyle,
                        remaining: remaining,
                        progress: progress,
                      ),
                    ),
                    const SizedBox(height: 32),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Text(
                        breakTips(l10n)[_tipIndex],
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 48),
                    HoldToExitButton(
                      label: l10n.emergencyExit,
                      hint: l10n.emergencyExitHint,
                      onExit: widget.onEmergencyExit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The emergency exit (FR-11): it only fires after being held for
/// [holdFor]; letting go earlier resets it. A ring shows the progress.
class HoldToExitButton extends StatefulWidget {
  const HoldToExitButton({
    super.key,
    required this.label,
    required this.hint,
    required this.onExit,
    this.holdFor = const Duration(seconds: 3),
  });

  final String label;
  final String hint;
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
      label: '${widget.label}. ${widget.hint}',
      child: Column(
        children: [
          // Raw pointer events: the hold starts at once, with no tap delay.
          Listener(
            onPointerDown: (_) => _press(),
            onPointerUp: (_) => _release(),
            onPointerCancel: (_) => _release(),
            child: SizedBox.square(
              dimension: 72,
              child: AnimatedBuilder(
                animation: _hold,
                builder: (context, child) => Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: _hold.value,
                      strokeWidth: 4,
                      color: scheme.error,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                    Icon(Icons.lock_open, color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(widget.label, style: Theme.of(context).textTheme.labelLarge),
          Text(
            widget.hint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
