import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import 'break_controller.dart';
import 'format.dart';
import 'history_screen.dart';
import 'providers.dart';

/// Countdown to the next break, quick actions and today's summary.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onStartBreak});

  /// Starts an active break now, through the app shell so the desktop
  /// integration (window on top, close disabled) applies too.
  final VoidCallback onStartBreak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(breakControllerProvider).value;
    if (session == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final now = ref.watch(tickerProvider).value ?? ref.read(nowProvider)();
    final controller = ref.read(breakControllerProvider.notifier);
    final st = session.schedulerState;
    final pausedUntil = st.pausedUntil;
    final isPaused =
        st.running &&
        (st.pausedIndefinitely ||
            (pausedUntil != null && pausedUntil.isAfter(now)));
    final next = session.nextBreak;

    final List<Widget> status;
    if (!st.running) {
      status = [
        Text(l10n.timerStopped, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          l10n.timerStoppedHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
      ];
    } else if (isPaused && pausedUntil != null) {
      status = [
        Text(
          l10n.pausedUntil(formatTime(context, pausedUntil)),
          style: theme.textTheme.titleLarge,
        ),
      ];
    } else if (next == null) {
      status = [
        Text(l10n.noBreaksScheduled, style: theme.textTheme.titleLarge),
      ];
    } else {
      status = [
        Text(
          next.kind == BreakKind.active
              ? l10n.nextActiveBreak
              : l10n.nextMicroBreak,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          formatCountdown(next.at.difference(now)),
          style: theme.textTheme.displayLarge,
        ),
        Text(
          ref.watch(breakWaitingProvider)
              ? l10n.breakWaiting
              : _whenText(context, l10n, next.at, now),
          style: theme.textTheme.bodyLarge,
        ),
      ];
    }

    final stopButton = OutlinedButton.icon(
      icon: const Icon(Icons.stop),
      label: Text(l10n.stop),
      onPressed: controller.stop,
    );
    final List<Widget> buttons;
    if (!st.running) {
      buttons = [
        FilledButton.icon(
          icon: const Icon(Icons.play_arrow),
          label: Text(l10n.start),
          onPressed: controller.start,
        ),
      ];
    } else if (isPaused) {
      buttons = [
        FilledButton.icon(
          icon: const Icon(Icons.play_arrow),
          label: Text(l10n.resume),
          onPressed: controller.resume,
        ),
        stopButton,
      ];
    } else {
      buttons = [
        FilledButton.icon(
          icon: const Icon(Icons.self_improvement),
          label: Text(l10n.startNow),
          onPressed: onStartBreak,
        ),
        MenuAnchor(
          menuChildren: [
            MenuItemButton(
              onPressed: () =>
                  controller.pause(duration: const Duration(minutes: 30)),
              child: Text(l10n.pause30min),
            ),
            MenuItemButton(
              onPressed: () =>
                  controller.pause(duration: const Duration(hours: 1)),
              child: Text(l10n.pause1h),
            ),
          ],
          builder: (context, menu, _) => OutlinedButton.icon(
            icon: const Icon(Icons.pause),
            label: Text(l10n.pause),
            onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          ),
        ),
        stopButton,
      ];
    }

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 24),
        ...status.map((w) => Center(child: w)),
        const SizedBox(height: 32),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: buttons,
        ),
        const SizedBox(height: 40),
        Text(l10n.todaySummary, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        DaySummary(day: DateTime(now.year, now.month, now.day)),
      ],
    );
  }
}

/// "at 9:00", "tomorrow at 9:00" or "Dec 9 at 9:00", relative to [now].
String _whenText(
  BuildContext context,
  AppLocalizations l10n,
  DateTime at,
  DateTime now,
) {
  final time = formatTime(context, at);
  final days = DateTime(
    at.year,
    at.month,
    at.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
  if (days <= 0) return l10n.atTime(time);
  if (days == 1) return l10n.tomorrowAtTime(time);
  final date = MaterialLocalizations.of(context).formatMediumDate(at);
  return l10n.onDateAtTime(date, time);
}
