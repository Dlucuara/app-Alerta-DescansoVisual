import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import 'break_controller.dart';
import 'format.dart';
import 'history_screen.dart';
import 'providers.dart';
import 'settings_screen.dart';
import 'sky.dart';
import 'theme.dart';
import 'timer_bar.dart';

/// Countdown to the next break over a sky that follows the time of day: the
/// sun sinks toward the horizon as the break nears. Below the horizon, the
/// quick actions and today's summary.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onStartBreak});

  /// Starts an active break now, through the app shell so the desktop
  /// integration (window on top, close disabled) applies too.
  final VoidCallback onStartBreak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(breakControllerProvider).value;
    if (session == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final now = ref.watch(tickerProvider).value ?? ref.read(nowProvider)();
    final st = session.schedulerState;
    final pausedUntil = st.pausedUntil;
    final isPaused =
        st.running &&
        (st.pausedIndefinitely ||
            (pausedUntil != null && pausedUntil.isAfter(now)));
    final waiting = ref.watch(breakWaitingProvider);
    final state = !st.running
        ? _State.stopped
        : isPaused
        ? _State.paused
        : _State.running;

    final next = session.nextBreak;
    // How far the countdown is; `null` when nothing is counting.
    final double? counted = switch (state) {
      _State.stopped => null,
      _State.paused => _pausedProgress(session, now),
      _State.running when waiting => 1,
      _State.running => next == null ? null : _progress(session, next, now),
    };

    final sky = skyAt(now);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Theme(
        data: groundTheme(context),
        child: Builder(
          builder: (context) => ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainer,
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _SkyView(
                          sky: sky,
                          progress: counted ?? 1.25, // set
                          dim: state == _State.paused,
                          header: _Header(
                            state: state,
                            progress: counted ?? 0,
                            now: now,
                          ),
                          status: _Status(
                            session: session,
                            state: state,
                            waiting: waiting,
                            now: now,
                            sky: sky,
                          ),
                        ),
                      ),
                      _Ground(
                        state: state,
                        onStartBreak: onStartBreak,
                        day: DateTime(now.year, now.month, now.day),
                      ),
                    ],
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

enum _State { running, paused, stopped }

/// How far the countdown has gone, 0 to 1, over the interval that leads to
/// [next] (the snooze length after a snooze).
double _progress(BreakSession session, ScheduledBreak next, DateTime now) {
  final s = session.settings;
  final span = session.schedulerState.snooze != null
      ? s.snoozeDuration
      : (next.kind == BreakKind.active ? s.activeBreak : s.microBreak).interval;
  if (span <= Duration.zero) return 1;
  final left = next.at.difference(now).inMilliseconds / span.inMilliseconds;
  return (1 - left).clamp(0.0, 1.0);
}

/// [_progress] at the moment the pause began: the countdown is frozen there.
double? _pausedProgress(BreakSession session, DateTime now) {
  final scheduler = BreakScheduler(session.settings);
  final at = session.schedulerState.pausedAt ?? now;
  final next = scheduler.nextBreak(
    scheduler.resume(session.schedulerState, at),
    at,
  );
  return next == null ? null : _progress(session, next, at);
}

/// The sky: text on the upper part, the sun moving in the lower part, which
/// ends at the horizon.
class _SkyView extends StatelessWidget {
  const _SkyView({
    required this.sky,
    required this.progress,
    required this.dim,
    required this.header,
    required this.status,
  });

  final Sky sky;
  final double progress;
  final bool dim;
  final Widget header;
  final Widget status;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    // The middle color under both halves hides the sub-pixel seam between
    // them.
    return ColoredBox(
      color: sky.middle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [sky.top, sky.middle],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [header, const SizedBox(height: 48), status],
                ),
              ),
            ),
          ),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 140),
              child: TweenAnimationBuilder<double>(
                // The sun rises into place when Home opens.
                tween: Tween(begin: still ? progress : 1.25, end: progress),
                duration: still ? Duration.zero : const Duration(seconds: 1),
                curve: Curves.easeOutCubic,
                builder: (context, p, _) => CustomPaint(
                  painter: SunPainter(sky: sky, progress: p, dim: dim),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.state,
    required this.progress,
    required this.now,
  });

  final _State state;
  final double progress;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.appTitle,
            style: text.titleMedium?.copyWith(
              color: skyText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: (MediaQuery.sizeOf(context).width * 0.35).clamp(96.0, 220.0),
          child: TimerBar(
            state: switch (state) {
              _State.running => TimerBarState.running,
              _State.paused => TimerBarState.paused,
              _State.stopped => TimerBarState.stopped,
            },
            progress: progress,
            label: switch (state) {
              _State.running => l10n.stateRunning,
              _State.paused => l10n.statePaused,
              _State.stopped => l10n.stateStopped,
            },
            now: now,
          ),
        ),
        const SizedBox(width: 8),
        SettingsButton(
          color: skyText,
          background: skyText.withValues(alpha: 0.12),
        ),
      ],
    );
  }
}

class _Status extends ConsumerWidget {
  const _Status({
    required this.session,
    required this.state,
    required this.waiting,
    required this.now,
    required this.sky,
  });

  final BreakSession session;
  final _State state;
  final bool waiting;
  final DateTime now;
  final Sky sky;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sub = skySubtext(sky);
    final title = text.headlineSmall?.copyWith(color: skyText);
    final body = text.bodyLarge?.copyWith(color: sub);
    final next = session.nextBreak;
    final pausedUntil = session.schedulerState.pausedUntil;

    final List<Widget> lines;
    if (state == _State.stopped) {
      lines = [
        Text(
          session.schedulerState.stoppedByInactivity
              ? l10n.timerStoppedInactive
              : l10n.timerStopped,
          style: title,
        ),
        const SizedBox(height: 8),
        Text(l10n.timerStoppedHint, style: body),
      ];
    } else if (state == _State.paused && pausedUntil != null) {
      lines = [
        Text(l10n.pausedUntil(formatTime(context, pausedUntil)), style: title),
      ];
    } else if (next == null) {
      lines = [Text(l10n.noBreaksScheduled, style: title)];
    } else {
      lines = [
        Text(
          next.kind == BreakKind.active
              ? l10n.nextActiveBreak
              : l10n.nextMicroBreak,
          style: text.titleMedium?.copyWith(color: sub),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            formatTimeLeft(l10n, next.at.difference(now)),
            style: text.displayLarge?.copyWith(
              color: skyText,
              fontSize: 88,
              height: 1.05,
              fontWeight: FontWeight.w600,
              letterSpacing: -2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          waiting ? l10n.breakWaiting : _whenText(context, l10n, next.at, now),
          style: body,
        ),
      ];
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [...lines, const SizedBox(height: 24)],
    );
  }
}

/// Below the horizon: one primary action, a secondary one, and the day line.
class _Ground extends ConsumerWidget {
  const _Ground({
    required this.state,
    required this.onStartBreak,
    required this.day,
  });

  final _State state;
  final VoidCallback onStartBreak;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(breakControllerProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    final secondaryStyle = FilledButton.styleFrom(
      minimumSize: const Size(64, 56),
      backgroundColor: scheme.surfaceContainerHigh,
      foregroundColor: scheme.onSurface,
      side: BorderSide(color: scheme.outline),
    );

    final List<Widget> actions = switch (state) {
      _State.stopped => [
        Expanded(
          child: _GlowButton(
            icon: Icons.play_arrow,
            label: l10n.start,
            onPressed: controller.start,
          ),
        ),
      ],
      _State.paused => [
        Expanded(
          child: _GlowButton(
            icon: Icons.play_arrow,
            label: l10n.resume,
            onPressed: controller.resume,
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.tonalIcon(
          style: secondaryStyle,
          icon: const Icon(Icons.stop),
          label: Text(l10n.stop),
          onPressed: controller.stop,
        ),
      ],
      _State.running => [
        Expanded(
          child: _GlowButton(
            icon: Icons.self_improvement,
            label: l10n.startNow,
            onPressed: onStartBreak,
          ),
        ),
        const SizedBox(width: 12),
        MenuAnchor(
          menuChildren: [
            MenuItemButton(
              leadingIcon: const Icon(Icons.pause),
              onPressed: () =>
                  controller.pause(duration: const Duration(minutes: 30)),
              child: Text(l10n.pause30min),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.pause),
              onPressed: () =>
                  controller.pause(duration: const Duration(hours: 1)),
              child: Text(l10n.pause1h),
            ),
            const Divider(),
            MenuItemButton(
              leadingIcon: const Icon(Icons.stop),
              onPressed: controller.stop,
              child: Text(l10n.stop),
            ),
          ],
          builder: (context, menu, _) => FilledButton.tonalIcon(
            style: secondaryStyle,
            icon: const Icon(Icons.pause),
            label: Text(l10n.pause),
            onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          ),
        ),
      ],
    };

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [groundTop, ground],
          // Ends early: a short window cuts this area at the bottom.
          stops: [0, 0.6],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: actions),
              const SizedBox(height: 16),
              _DayLine(day: day),
            ],
          ),
        ),
      ),
    );
  }
}

/// The primary action: a filled pill whose color brightens along its length,
/// like light at the horizon.
class _GlowButton extends StatelessWidget {
  const _GlowButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final start = scheme.primary;
    final hsl = HSLColor.fromColor(start);
    final end = hsl
        .withSaturation((hsl.saturation + 0.15).clamp(0.0, 1.0))
        .withLightness((hsl.lightness - 0.16).clamp(0.0, 1.0))
        .toColor();
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        gradient: LinearGradient(colors: [start, end]),
      ),
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          backgroundColor: Colors.transparent,
          foregroundColor: scheme.onPrimary,
          shadowColor: Colors.transparent,
        ),
        icon: Icon(icon),
        label: Text(label),
        onPressed: onPressed,
      ),
    );
  }
}

/// "Today: 2 done · 1 away from the screen", listing only what happened.
class _DayLine extends ConsumerWidget {
  const _DayLine({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final events = ref.watch(eventsOnDayProvider(day)).value ?? const [];
    final items = outcomeCounts(l10n, events);
    return Text(
      items.isEmpty ? l10n.todayNone : l10n.todayLine(items.join(' · ')),
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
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
