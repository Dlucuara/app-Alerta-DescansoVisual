import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'providers.dart';
import 'sky.dart';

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

/// Whether the eyes actually rested: a finished break or time away.
bool rested(BreakOutcome o) =>
    o == BreakOutcome.completed || o == BreakOutcome.away;

/// "2 done", "1 away from the screen"... for the outcomes that happened, in a
/// fixed order (RF-09).
List<String> outcomeCounts(AppLocalizations l10n, List<BreakEvent> events) => [
  for (final o in BreakOutcome.values)
    if (events.where((e) => e.outcome == o).length case final n when n > 0)
      switch (o) {
        BreakOutcome.completed => l10n.todayCompleted(n),
        BreakOutcome.snoozed => l10n.todaySnoozed(n),
        BreakOutcome.skipped => l10n.todaySkipped(n),
        BreakOutcome.interrupted => l10n.todayInterrupted(n),
        BreakOutcome.away => l10n.todayAway(n),
      },
];

/// Break history by day: the day drawn as a band of sky with a mark at each
/// break, then the list. Arrows or a swipe change the day (RF-09).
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
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final now = ref.watch(tickerProvider).value ?? ref.read(nowProvider)();
    final isToday = _day == DateTime(now.year, now.month, now.day);
    final events = ref.watch(eventsOnDayProvider(_day)).value ?? const [];
    final counts = outcomeCounts(l10n, events);

    return GestureDetector(
      // Swipe right for the day before, left for the day after.
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v > 300) _moveDay(-1);
        if (v < -300 && !isToday) _moveDay(1);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
                      : localizations.formatFullDate(_day),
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
        ],
      ),
    );
  }
}

/// Outcome icon in a tonal circle: filled tone when the eyes rested.
class _OutcomeBadge extends StatelessWidget {
  const _OutcomeBadge({required this.outcome});

  final BreakOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final good = rested(outcome);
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
                painter: _DayBandPainter(day: day, events: events, now: now),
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

class _DayBandPainter extends CustomPainter {
  _DayBandPainter({required this.day, required this.events, this.now});

  final DateTime day;
  final List<BreakEvent> events;
  final DateTime? now;

  double _x(DateTime t, Size size) =>
      size.width * (t.difference(day).inSeconds / Duration.secondsPerDay);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // The sky's middle tone, hour by hour; light marks keep their contrast.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            for (var h = 0; h <= 24; h++)
              skyAt(day.add(Duration(hours: h))).middle,
          ],
        ).createShader(rect),
    );

    final cy = size.height / 2;
    if (now case final now?) {
      canvas.drawLine(
        Offset(_x(now, size), 10),
        Offset(_x(now, size), size.height - 10),
        Paint()
          ..color = skyText.withValues(alpha: 0.5)
          ..strokeWidth = 2,
      );
    }
    // Breaks a few minutes apart would cover each other: move every other
    // one of a close run up and down.
    final sorted = [...events]..sort((a, b) => a.at.compareTo(b.at));
    double? lastX;
    var shift = 0;
    for (final e in sorted) {
      final x = _x(e.at, size);
      shift = lastX != null && x - lastX < 16 ? shift + 1 : 0;
      lastX = x;
      final dy = shift == 0 ? 0.0 : (shift.isOdd ? -14.0 : 14.0);
      final c = Offset(x, cy + dy);
      if (rested(e.outcome)) {
        canvas.drawCircle(c, 7, Paint()..color = skyText);
      } else {
        canvas.drawCircle(
          c,
          6,
          Paint()
            ..color = skyText
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DayBandPainter old) =>
      old.day != day || old.events != events || old.now != now;
}
