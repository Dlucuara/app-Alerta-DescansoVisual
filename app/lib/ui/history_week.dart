import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import 'day_band.dart';
import 'format.dart';
import 'history_screen.dart';
import 'providers.dart';

/// First day of the week of [day], by the user's language (Monday in
/// Spanish, Sunday in American English).
DateTime weekStart(BuildContext context, DateTime day) {
  final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
  final back = (day.weekday % 7 - first + 7) % 7;
  return DateTime(day.year, day.month, day.day - back);
}

/// The week of [selected] in numbers (FR-16): how many active breaks were
/// rested, compared with the week before, and a band of sky per day that
/// shows at what time breaks were taken or lost.
class HistoryWeek extends ConsumerWidget {
  const HistoryWeek({
    super.key,
    required this.selected,
    required this.today,
    required this.onSelect,
    required this.onMoveWeek,
  });

  /// The day whose details show under the bands.
  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;

  /// Goes one week back (-1) or forward (1).
  final ValueChanged<int> onMoveWeek;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final soft = theme.colorScheme.onSurfaceVariant;
    final start = weekStart(context, selected);
    final current = start == weekStart(context, today);
    final stats = WeekStats.from(
      ref.watch(eventsOfWeekProvider(start)).value ?? const [],
      start: start,
      now: today,
    );
    final last = stats.days.last.day;

    // The usual waking hours; the whole day if any break fell outside.
    final wide = stats.days
        .expand((d) => d.breaks)
        .any((e) => e.at.hour < 6 || e.at.hour >= 22);
    final (from, to) = wide ? (0, 24) : (6, 22);

    final count = stats.count;
    final percent = stats.percent;
    final micro = stats.micro;
    final lostHour = stats.lostHour;
    String hour(int h) => formatTime(context, DateTime(2000, 1, 1, h));
    final facts = [
      if (stats.outcomes.isNotEmpty)
        [
          for (final MapEntry(key: o, value: n) in stats.outcomes.entries)
            outcomeCount(l10n, o, n),
        ].join(' · '),
      if (stats.snoozes > 0) l10n.weekSnoozes(stats.snoozes),
      if (lostHour != null)
        l10n.weekLostHours(hour(lostHour), hour(lostHour + WeekStats.lostSpan)),
      if (micro.total > 0) l10n.weekMicro(micro.rested, micro.total),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l10n.previousWeek,
              icon: const Icon(Icons.chevron_left),
              onPressed: () => onMoveWeek(-1),
            ),
            Expanded(
              child: Text(
                current
                    ? l10n.thisWeek
                    : '${loc.formatShortMonthDay(start)} – '
                          '${loc.formatShortMonthDay(last)}',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: l10n.nextWeek,
              icon: const Icon(Icons.chevron_right),
              onPressed: current ? null : () => onMoveWeek(1),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: percent == null
              ? Text(
                  l10n.weekEmpty,
                  style: theme.textTheme.bodyLarge?.copyWith(color: soft),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: 10,
                      children: [
                        Text(
                          l10n.weekPercent(percent),
                          style: theme.textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            l10n.weekRested(count.rested, count.total),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: soft,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (stats.previousPercent case final before?)
                      Text(
                        _comparison(l10n, percent - before, current: current),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: soft,
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        for (final d in stats.days)
          _DayRow(
            stats: d,
            from: from,
            to: to,
            selected: d.day == selected,
            onTap: d.day.isAfter(today) ? null : () => onSelect(d.day),
          ),
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: _DayRow.nameWidth + 4,
              end: _DayRow.countWidth + 4,
              top: 2,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i <= 4; i++)
                  Text(
                    '${from + (to - from) * i ~/ 4}',
                    style: theme.textTheme.labelSmall?.copyWith(color: soft),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 20,
          runSpacing: 4,
          children: [
            _Key(label: l10n.weekKeyRested, filled: true),
            _Key(label: l10n.weekKeyLost, filled: false),
          ],
        ),
        const SizedBox(height: 12),
        _DayDetail(stats: stats.days.firstWhere((d) => d.day == selected)),
        const SizedBox(height: 4),
        for (final fact in facts)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: Text(
              fact,
              style: theme.textTheme.bodyMedium?.copyWith(color: soft),
            ),
          ),
      ],
    );
  }

  static String _comparison(
    AppLocalizations l10n,
    int points, {
    required bool current,
  }) {
    final change = points == 0
        ? l10n.weekSame
        : points > 0
        ? l10n.weekMore(points)
        : l10n.weekLess(-points);
    return current ? l10n.weekVsSameDays(change) : l10n.weekVsPrevious(change);
  }
}

String _capitalized(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// "Wednesday 16", in the user's language.
String _dayName(BuildContext context, DateTime day) {
  final locale = Localizations.localeOf(context).toString();
  return '${_capitalized(DateFormat.EEEE(locale).format(day))} ${day.day}';
}

String _dayLine(BuildContext context, DayStats stats) {
  final l10n = AppLocalizations.of(context);
  final (:rested, :total) = stats.count;
  return '${_dayName(context, stats.day)}: '
      '${total == 0 ? l10n.weekDayNone : l10n.weekDayCount(rested, total)}';
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.stats,
    required this.from,
    required this.to,
    required this.selected,
    required this.onTap,
  });

  static const nameWidth = 44.0;
  static const countWidth = 48.0;

  final DayStats stats;
  final int from;
  final int to;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final (:rested, :total) = stats.count;
    final radius = BorderRadius.circular(12);
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: _dayLine(context, stats),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected
            ? theme.colorScheme.surfaceContainerHigh
            : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
            child: Row(
              children: [
                SizedBox(
                  width: nameWidth,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      _capitalized(DateFormat.E(locale).format(stats.day)),
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      height: 34,
                      child: CustomPaint(
                        painter: DayBandPainter(
                          day: stats.day,
                          events: stats.breaks,
                          from: from,
                          to: to,
                          markRadius: 5.5,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: countWidth,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      total == 0 ? '–' : '$rested/$total',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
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

/// What a mark on the bands means.
class _Key extends StatelessWidget {
  const _Key({required this.label, required this.filled});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(width: 4),
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? color : null,
            border: Border.all(color: color, width: 2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// The selected day in words: how many breaks, and when some were lost.
class _DayDetail extends StatelessWidget {
  const _DayDetail({required this.stats});

  final DayStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lost = stats.breaks.where((e) => !e.outcome.rested);
    return Semantics(
      liveRegion: true,
      child: Material(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_dayLine(context, stats), style: theme.textTheme.titleSmall),
              if (stats.breaks.isNotEmpty)
                Text(
                  lost.isEmpty
                      ? l10n.weekNoneLost
                      : [
                          for (final e in lost)
                            l10n.weekLostAt(
                              outcomeLabel(l10n, e.outcome),
                              formatTime(context, e.at),
                            ),
                        ].join(' · '),
                  style: theme.textTheme.bodyMedium,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
