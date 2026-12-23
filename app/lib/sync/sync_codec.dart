import '../core/core.dart';

/// JSON shape of the settings and scheduler state shared between devices
/// (ADR 0007). Durations are in seconds and times in UTC ISO 8601. Missing
/// keys fall back to the defaults, so an older app can read what a newer one
/// wrote.

Map<String, Object?> settingsToJson(BreakSettings s) => {
  'activeEnabled': s.activeBreak.enabled,
  'activeIntervalSeconds': s.activeBreak.interval.inSeconds,
  'activeDurationSeconds': s.activeBreak.duration.inSeconds,
  'microEnabled': s.microBreak.enabled,
  'microIntervalSeconds': s.microBreak.interval.inSeconds,
  'microDurationSeconds': s.microBreak.duration.inSeconds,
  'activeHoursEnabled': s.activeHours.enabled,
  'activeHoursStartMinutes': s.activeHours.start.minutesSinceMidnight,
  'activeHoursEndMinutes': s.activeHours.end.minutesSinceMidnight,
  'snoozeSeconds': s.snoozeDuration.inSeconds,
  'maxConsecutiveSnoozes': s.maxConsecutiveSnoozes,
  'microSkipMarginSeconds': s.microSkipMargin.inSeconds,
  'guidedBlink': s.guidedBlink,
  'blinkCues': s.blinkCues,
};

/// Reads settings written by [settingsToJson]. Returns `null` if the result
/// is outside the allowed ranges.
BreakSettings? settingsFromJson(Map<String, dynamic> j) {
  const d = BreakSettings();
  Duration seconds(String key, Duration fallback) {
    final v = j[key];
    return v is int ? Duration(seconds: v) : fallback;
  }

  bool flag(String key, bool fallback) {
    final v = j[key];
    return v is bool ? v : fallback;
  }

  DayTime dayTime(String key, DayTime fallback) {
    final v = j[key];
    if (v is! int || v < 0 || v >= 24 * 60) return fallback;
    return DayTime(v ~/ 60, v % 60);
  }

  final maxSnoozes = j['maxConsecutiveSnoozes'];
  final s = BreakSettings(
    activeBreak: BreakRule(
      enabled: flag('activeEnabled', d.activeBreak.enabled),
      interval: seconds('activeIntervalSeconds', d.activeBreak.interval),
      duration: seconds('activeDurationSeconds', d.activeBreak.duration),
    ),
    microBreak: BreakRule(
      enabled: flag('microEnabled', d.microBreak.enabled),
      interval: seconds('microIntervalSeconds', d.microBreak.interval),
      duration: seconds('microDurationSeconds', d.microBreak.duration),
    ),
    activeHours: ActiveHours(
      start: dayTime('activeHoursStartMinutes', d.activeHours.start),
      end: dayTime('activeHoursEndMinutes', d.activeHours.end),
      enabled: flag('activeHoursEnabled', d.activeHours.enabled),
    ),
    snoozeDuration: seconds('snoozeSeconds', d.snoozeDuration),
    maxConsecutiveSnoozes: maxSnoozes is int
        ? maxSnoozes
        : d.maxConsecutiveSnoozes,
    microSkipMargin: seconds('microSkipMarginSeconds', d.microSkipMargin),
    guidedBlink: flag('guidedBlink', d.guidedBlink),
    blinkCues: flag('blinkCues', d.blinkCues),
  );
  return s.isValid ? s : null;
}

Map<String, Object?> schedulerStateToJson(SchedulerState s) => {
  'lastActiveBreakAt': _time(s.lastActiveBreakAt),
  'lastMicroBreakAt': _time(s.lastMicroBreakAt),
  'snoozeKind': s.snooze?.kind.name,
  'snoozeUntil': _time(s.snooze?.until),
  'consecutiveSnoozes': s.consecutiveSnoozes,
  'pausedAt': _time(s.pausedAt),
  'pausedUntil': _time(s.pausedUntil),
  'pausedIndefinitely': s.pausedIndefinitely,
  'running': s.running,
  'stoppedByInactivity': s.stoppedByInactivity,
  'ongoingKind': s.ongoingBreak?.kind.name,
  'ongoingStartedAt': _time(s.ongoingBreak?.startedAt),
  'ongoingDurationSeconds': s.ongoingBreak?.duration.inSeconds,
};

SchedulerState schedulerStateFromJson(Map<String, dynamic> j) {
  final kindName = j['snoozeKind'];
  final kind = BreakKind.values.where((k) => k.name == kindName).firstOrNull;
  final until = _parse(j['snoozeUntil']);
  final snoozes = j['consecutiveSnoozes'];
  final ongoingKind = BreakKind.values.asNameMap()[j['ongoingKind']];
  final ongoingStart = _parse(j['ongoingStartedAt']);
  final ongoingSeconds = j['ongoingDurationSeconds'];
  return SchedulerState(
    lastActiveBreakAt: _parse(j['lastActiveBreakAt']),
    lastMicroBreakAt: _parse(j['lastMicroBreakAt']),
    snooze: kind != null && until != null ? (kind: kind, until: until) : null,
    consecutiveSnoozes: snoozes is int ? snoozes : 0,
    pausedAt: _parse(j['pausedAt']),
    pausedUntil: _parse(j['pausedUntil']),
    pausedIndefinitely: j['pausedIndefinitely'] == true,
    running: j['running'] != false,
    // Missing when an older version of the app sent it.
    stoppedByInactivity: j['stoppedByInactivity'] == true,
    ongoingBreak:
        ongoingKind != null && ongoingStart != null && ongoingSeconds is int
        ? (
            kind: ongoingKind,
            startedAt: ongoingStart,
            duration: Duration(seconds: ongoingSeconds),
          )
        : null,
  );
}

String? _time(DateTime? t) => t?.toUtc().toIso8601String();

DateTime? _parse(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;
