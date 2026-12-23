import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import 'day_band.dart';
import 'format.dart';
import 'history_week.dart';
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

/// "2 done", "1 away from the screen"...
String outcomeCount(AppLocalizations l10n, BreakOutcome o, int n) =>
    switch (o) {
      BreakOutcome.completed => l10n.todayCompleted(n),
      BreakOutcome.snoozed => l10n.todaySnoozed(n),
      BreakOutcome.skipped => l10n.todaySkipped(n),
      BreakOutcome.interrupted => l10n.todayInterrupted(n),
      BreakOutcome.away => l10n.todayAway(n),
    };

/// [outcomeCount] for the outcomes that happened, in a fixed order (RF-09).
List<String> outcomeCounts(AppLocalizations l10n, List<BreakEvent> events) => [
  for (final o in BreakOutcome.values)
    if (events.where((e) => e.outcome == o).length case final n when n > 0)
      outcomeCount(l10n, o, n),
];

/// Break history by day: the day drawn as a band of sky with a mark at each
/// break, then the list (RF-09); or by week, in numbers (FR-16). Arrows or a
/// swipe change the day or the week.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late DateTime _day;
  bool _week = false;

  @override
  void initState() {
    super.initState();
    final now = ref.read(nowProvider)();
    _day = DateTime(now.year, now.month, now.day);
  }

  void _moveDay(int days) =>
      setState(() => _day = DateTime(_day.year, _day.month, _day.day + days));

  /// The same day of another week, not past today.
  void _moveWeek(int weeks) {
    final now = ref.read(nowProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(_day.year, _day.month, _day.day + 7 * weeks);
    setState(() => _day = day.isAfter(today) ? today : day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(tickerProvider).value ?? ref.read(nowProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final isLast = _week
        ? weekStart(context, _day) == weekStart(context, today)
        : _day == today;
    final move = _week ? _moveWeek : _moveDay;

    return GestureDetector(
      // Swipe right for the day (or week) before, left for the one after.
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v > 300) move(-1);
        if (v < -300 && !isLast) move(1);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Center(
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(l10n.historyDay)),
                ButtonSegment(value: true, label: Text(l10n.historyWeek)),
              ],
              selected: {_week},
              onSelectionChanged: (s) => setState(() => _week = s.single),
            ),
          ),
          const SizedBox(height: 8),
          if (_week)
            HistoryWeek(
              selected: _day,
              today: today,
              onSelect: (d) => setState(() => _day = d),
              onMoveWeek: _moveWeek,
            )
          else
            ..._dayView(context, now),
        ],
      ),
    );
  }

  List<Widget> _dayView(BuildContext context, DateTime now) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final isToday = _day == DateTime(now.year, now.month, now.day);
    final events = ref.watch(eventsOnDayProvider(_day)).value ?? const [];
    final counts = outcomeCounts(l10n, events);

    return [
      Row(
        children: [
          IconButton(
            tooltip: l10n.previousDay,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _moveDay(-1),
          ),
          Expanded(
            child: Text(
              isToday ? l10n.todaySummary : localizations.formatFullDate(_day),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ),
          IconButton(
            tooltip: l10n.nextDay,
            icon: const Icon(Icons.chevron_right),
            onPressed: isToday ? null : () => _moveDay(1),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _DayBand(day: _day, events: events, now: isToday ? now : null),
      const SizedBox(height: 16),
      if (counts.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            counts.join(' · '),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      const SizedBox(height: 8),
      if (events.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Text(
            l10n.historyEmpty,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        )
      else
        for (final e in events.reversed)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: _OutcomeBadge(outcome: e.outcome),
            title: Text(
              e.kind == BreakKind.active
                  ? l10n.breakActiveTitle
                  : l10n.breakMicroTitle,
            ),
            subtitle: Text(outcomeLabel(l10n, e.outcome)),
            trailing: Text(
              formatTime(context, e.at),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
    ];
  }
}

/// Outcome icon in a tonal circle: filled tone when the eyes rested.
class _OutcomeBadge extends StatelessWidget {
  const _OutcomeBadge({required this.outcome});

  final BreakOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final good = outcome.rested;
    return CircleAvatar(
      radius: 20,
      backgroundColor: good ? c.secondaryContainer : c.surfaceContainerHighest,
      foregroundColor: good ? c.onSecondaryContainer : c.onSurfaceVariant,
      child: Icon(outcomeIcon(outcome), size: 22),
    );
  }
}

/// The day from midnight to midnight as a band of sky, with a mark at the
/// time of each break: filled when the eyes rested, a ring otherwise. The list
/// below says the same in words, so the band is hidden from screen readers.
class _DayBand extends StatelessWidget {
  const _DayBand({required this.day, required this.events, this.now});

  final DateTime day;
  final List<BreakEvent> events;

  /// Set on today, to mark the current time.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 64,
              child: CustomPaint(
                painter: DayBandPainter(day: day, events: events, now: now),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final h in [0, 6, 12, 18, 24])
                Text(h.toString(), style: labelStyle),
            ],
          ),
        ],
      ),
    );
  }
}
