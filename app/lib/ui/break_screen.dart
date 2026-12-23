import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import 'break_controller.dart';
import 'break_scene.dart';
import 'break_timer.dart';
import 'guided_blink.dart';
import 'providers.dart';
import 'theme.dart';

/// Suggestions shown during a break (RF-04), one picked at random.
List<String> breakTips(AppLocalizations l10n) => [
  l10n.tipLookFar,
  l10n.tipBlink,
  l10n.tipCloseEyes,
  l10n.tipStretch,
  l10n.tipWalk,
  l10n.tipNeck,
  l10n.tipWater,
];

const breakTipCount = 7;

/// Opens the break screen and waits until the break ends. Returns how it
/// ended, or `null` if the screen was closed another way: for example when
/// [closed] completes because the break ended on another device. Then
/// nothing is recorded here. With [blink] it starts with guided blinking,
/// and [onBlinkCue] sounds or vibrates at each step.
Future<BreakOutcome?> showBreakScreen(
  BuildContext context, {
  required BreakKind kind,
  required Duration duration,
  Future<void>? closed,
  BlinkCue? blink,
  void Function(BlinkStep step)? onBlinkCue,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<BreakOutcome>(
      fullscreenDialog: true,
      builder: (_) => BreakScreen(
        kind: kind,
        duration: duration,
        closed: closed,
        blink: blink,
        onBlinkCue: onBlinkCue,
      ),
    ),
  );
}

/// Full-screen break screen with a countdown and a suggestion (RF-04), over
/// a sky that goes from dusk to dawn while the break runs.
class BreakScreen extends ConsumerStatefulWidget {
  const BreakScreen({
    super.key,
    required this.kind,
    required this.duration,
    this.random,
    this.closed,
    this.blink,
    this.onBlinkCue,
  });

  final BreakKind kind;
  final Duration duration;

  /// Closes the screen without recording anything when it completes.
  final Future<void>? closed;

  /// Starts with guided blinking (FR-19), with this kind of cue.
  final BlinkCue? blink;
  final void Function(BlinkStep step)? onBlinkCue;

  /// Picks the suggestion; injectable for tests.
  final Random? random;

  @override
  ConsumerState<BreakScreen> createState() => _BreakScreenState();
}

class _BreakScreenState extends ConsumerState<BreakScreen> {
  late final DateTime _endsAt;
  late final int _tipIndex;
  bool _finished = false;
  late bool _blinking = widget.blink != null;

  @override
  void initState() {
    super.initState();
    _endsAt = ref.read(nowProvider)().add(widget.duration);
    _tipIndex = (widget.random ?? Random()).nextInt(breakTipCount);
    widget.closed?.then((_) {
      if (!mounted || _finished) return;
      _finished = true;
      Navigator.of(context).pop();
    });
  }

  Future<void> _finish(BreakOutcome outcome) async {
    if (_finished) return;
    setState(() => _finished = true);
    await ref
        .read(breakControllerProvider.notifier)
        .recordOutcome(widget.kind, outcome);
    if (mounted) Navigator.of(context).pop(outcome);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(tickerProvider, (_, next) {
      final now = next.value;
      if (now != null && !now.isBefore(_endsAt)) {
        _finish(BreakOutcome.completed);
      }
    });

    final l10n = AppLocalizations.of(context);
    final now = ref.watch(tickerProvider).value ?? ref.read(nowProvider)();
    final remaining = _endsAt.difference(now);
    final total = widget.duration.inMilliseconds;
    final progress = total == 0
        ? 1.0
        : 1 - (remaining.inMilliseconds / total).clamp(0, 1);
    final session = ref.watch(breakControllerProvider).value;
    final canSnooze = session?.canSnooze ?? false;
    final snoozeMinutes = session?.settings.snoozeDuration.inMinutes ?? 5;
    final title = widget.kind == BreakKind.active
        ? l10n.breakActiveTitle
        : l10n.breakMicroTitle;

    // Always dark and calm, tinted with the user's accent color.
    final look = ref.watch(appearanceProvider).value ?? const Appearance();
    final theme = buildTheme(
      look.accent,
      Brightness.dark,
      system: ref.watch(systemColorProvider).value,
    );

    final actions = Wrap(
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
          onPressed: canSnooze && !_finished
              ? () => _finish(BreakOutcome.snoozed)
              : null,
          child: Text(l10n.snooze(snoozeMinutes)),
        ),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(64, 56)),
          onPressed: _finished ? null : () => _finish(BreakOutcome.skipped),
          child: Text(l10n.skip),
        ),
      ],
    );

    return PopScope(
      canPop: false,
      // Light status bar icons over the dark break screen.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Theme(
          data: theme,
          child: Scaffold(
            body: _blinking
                ? GuidedBlink(
                    remaining: remaining,
                    progress: progress.toDouble(),
                    cue: widget.blink!,
                    onCue: widget.onBlinkCue ?? (_) {},
                    onDone: () => setState(() => _blinking = false),
                    actions: actions,
                  )
                : BreakScene(
                    title: title,
                    progress: progress.toDouble(),
                    tip: widget.blink != null
                        ? l10n.blinkDone
                        : breakTips(l10n)[_tipIndex],
                    timer: BreakTimer(
                      style: look.timerStyle,
                      remaining: remaining,
                      progress: progress.toDouble(),
                    ),
                    actions: actions,
                  ),
          ),
        ),
      ),
    );
  }
}
