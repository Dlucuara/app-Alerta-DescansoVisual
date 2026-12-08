import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import 'break_controller.dart';
import 'format.dart';
import 'providers.dart';
import 'theme.dart';

/// Opens the break screen and waits until the break ends.
Future<void> showBreakScreen(
  BuildContext context, {
  required BreakKind kind,
  required Duration duration,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => BreakScreen(kind: kind, duration: duration),
    ),
  );
}

/// Full-screen, dark break screen with a countdown and a suggestion (RF-04).
class BreakScreen extends ConsumerStatefulWidget {
  const BreakScreen({
    super.key,
    required this.kind,
    required this.duration,
    this.random,
  });

  final BreakKind kind;
  final Duration duration;

  /// Picks the suggestion; injectable for tests.
  final Random? random;

  @override
  ConsumerState<BreakScreen> createState() => _BreakScreenState();
}

class _BreakScreenState extends ConsumerState<BreakScreen> {
  late final DateTime _endsAt;
  late final int _tipIndex;
  bool _finished = false;

  static List<String> _tips(AppLocalizations l10n) => [
    l10n.tipLookFar,
    l10n.tipBlink,
    l10n.tipCloseEyes,
    l10n.tipStretch,
    l10n.tipWalk,
    l10n.tipNeck,
    l10n.tipWater,
  ];

  @override
  void initState() {
    super.initState();
    _endsAt = ref.read(nowProvider)().add(widget.duration);
    _tipIndex = (widget.random ?? Random()).nextInt(7);
  }

  Future<void> _finish(BreakOutcome outcome) async {
    if (_finished) return;
    setState(() => _finished = true);
    await ref
        .read(breakControllerProvider.notifier)
        .recordOutcome(widget.kind, outcome);
    if (mounted) Navigator.of(context).pop();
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
    final accent =
        ref.watch(appearanceProvider).value?.accent ?? AccentColor.teal;
    final theme = buildTheme(accent, Brightness.dark);

    return PopScope(
      canPop: false,
      child: Theme(
        data: theme,
        child: Scaffold(
          backgroundColor: theme.colorScheme.surfaceContainerLowest,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 32),
                    ConstrainedBox(
                      // Big enough to read from a step back; shrinks on
                      // narrow phones.
                      constraints: const BoxConstraints(
                        maxWidth: 300,
                        maxHeight: 300,
                      ),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: progress.toDouble(),
                              strokeWidth: 12,
                              backgroundColor:
                                  theme.colorScheme.surfaceContainerHighest,
                            ),
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: FittedBox(
                                  child: Text(
                                    formatCountdown(remaining),
                                    style: theme.textTheme.displayLarge
                                        ?.copyWith(
                                          fontSize: 64,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Text(
                        _tips(l10n)[_tipIndex],
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 40),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: canSnooze && !_finished
                              ? () => _finish(BreakOutcome.snoozed)
                              : null,
                          child: Text(l10n.snooze(snoozeMinutes)),
                        ),
                        TextButton(
                          onPressed: _finished
                              ? null
                              : () => _finish(BreakOutcome.skipped),
                          child: Text(l10n.skip),
                        ),
                      ],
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
