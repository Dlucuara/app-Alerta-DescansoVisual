import '../core/core.dart';

/// What the user's other devices need to follow a change with the app
/// closed (push, ADR 0007): the break in progress and the next break, each
/// with the break that follows it. Every device shares the settings and the
/// scheduler state, so the sender computes the same breaks they would.
/// Times are milliseconds since the epoch.
Map<String, Object?> pushPayload(
  BreakSettings settings,
  SchedulerState state,
  DateTime now, {
  required DateTime changedAt,
}) {
  final scheduler = BreakScheduler(settings);

  Map<String, Object?>? followUp(BreakKind kind, DateTime end) {
    final f = scheduler.followUpAfter(state, kind, end);
    if (f == null) return null;
    return {
      'delayMs': f.delay.inMilliseconds,
      'kind': f.kind.name,
      'durationMs': f.duration.inMilliseconds,
      'repeat': f.repeat,
    };
  }

  final ongoing = BreakScheduler.ongoingAt(state, now);
  final next = scheduler.nextBreak(state, now);
  return {
    'changedAt': changedAt.millisecondsSinceEpoch,
    'ongoing': ongoing == null
        ? null
        : {
            'kind': ongoing.kind.name,
            'startedAt': ongoing.startedAt.millisecondsSinceEpoch,
            'durationMs': ongoing.duration.inMilliseconds,
            'followUp': followUp(
              ongoing.kind,
              ongoing.startedAt.add(ongoing.duration),
            ),
          },
    'next': next == null
        ? null
        : {
            'at': next.at.millisecondsSinceEpoch,
            'kind': next.kind.name,
            'durationMs': next.duration.inMilliseconds,
            'followUp': followUp(next.kind, next.at.add(next.duration)),
          },
  };
}
