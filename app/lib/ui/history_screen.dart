import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'providers.dart';

IconData outcomeIcon(BreakOutcome o) => switch (o) {
  BreakOutcome.completed => Icons.check_circle_outline,
  BreakOutcome.snoozed => Icons.snooze,
  BreakOutcome.skipped => Icons.cancel_outlined,
  BreakOutcome.interrupted => Icons.front_hand_outlined,
  BreakOutcome.away => Icons.directions_walk,
};

String outcomeLabel(AppLocalizations l10n, BreakOutcome o) => switch (o) {
  BreakOutcome.completed => l10n.outcomeCompleted,
  BreakOutcome.snoozed => l10n.outcomeSnoozed,
  BreakOutcome.skipped => l10n.outcomeSkipped,
  BreakOutcome.interrupted => l10n.outcomeInterrupted,
  BreakOutcome.away => l10n.outcomeAway,
};

/// Counts per outcome for one day (RF-09).
class DaySummary extends ConsumerWidget {
  const DaySummary({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final events = ref.watch(eventsOnDayProvider(day)).value ?? const [];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in BreakOutcome.values)
          Chip(
            avatar: Icon(outcomeIcon(o), size: 18),
            label: Text(
              '${outcomeLabel(l10n, o)}: ${events.where((e) => e.outcome == o).length}',
            ),
          ),
      ],
    );
  }
}

/// Break history by day, with day navigation (RF-09).
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late DateTime _day;

  @override
  void initState() {
    super.initState();
    final now = ref.read(nowProvider)();
    _day = DateTime(now.year, now.month, now.day);
  }

  void _moveDay(int days) =>
      setState(() => _day = DateTime(_day.year, _day.month, _day.day + days));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localizations = MaterialLocalizations.of(context);
    final now = ref.read(nowProvider)();
    final isToday = _day == DateTime(now.year, now.month, now.day);
    final events = ref.watch(eventsOnDayProvider(_day)).value ?? const [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l10n.previousDay,
              icon: const Icon(Icons.chevron_left),
              onPressed: () => _moveDay(-1),
            ),
            Expanded(
              child: Text(
                isToday
                    ? l10n.todaySummary
                    : localizations.formatMediumDate(_day),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: l10n.nextDay,
              icon: const Icon(Icons.chevron_right),
              onPressed: isToday ? null : () => _moveDay(1),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DaySummary(day: _day),
        const SizedBox(height: 16),
        if (events.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.historyEmpty, textAlign: TextAlign.center),
          )
        else
          for (final e in events.reversed)
            ListTile(
              leading: Icon(outcomeIcon(e.outcome)),
              title: Text(
                e.kind == BreakKind.active
                    ? l10n.breakActiveTitle
                    : l10n.breakMicroTitle,
              ),
              subtitle: Text(outcomeLabel(l10n, e.outcome)),
              trailing: Text(formatTime(context, e.at)),
            ),
      ],
    );
  }
}
