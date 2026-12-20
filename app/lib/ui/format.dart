import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Formats a countdown as `m:ss`, or `h:mm:ss` from one hour.
String formatCountdown(Duration d) {
  if (d.isNegative) d = Duration.zero;
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

/// Formats a time of day with the user's locale (for example 14:05 or 2:05 PM).
String formatTime(BuildContext context, DateTime t) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(t),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// Time left on Home, readable at a glance: "1 h 5 min", "19 min" or, in the
/// last minute, "45 s". Minutes round down, like a phone's "in 19 minutes".
String formatTimeLeft(AppLocalizations l10n, Duration d) {
  if (d.isNegative) d = Duration.zero;
  if (d.inMinutes < 1) return l10n.timeLeftSeconds(d.inSeconds);
  if (d.inHours < 1) return l10n.timeLeftMinutes(d.inMinutes);
  final minutes = d.inMinutes.remainder(60);
  if (minutes == 0) return l10n.timeLeftHoursOnly(d.inHours);
  return l10n.timeLeftHours(d.inHours, minutes);
}
