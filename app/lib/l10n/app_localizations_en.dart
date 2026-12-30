// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Off Screen';

  @override
  String get navHome => 'Home';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get nextActiveBreak => 'Next active break';

  @override
  String get nextMicroBreak => 'Next 20-20-20 break';

  @override
  String atTime(String time) {
    return 'at $time';
  }

  @override
  String tomorrowAtTime(String time) {
    return 'tomorrow at $time';
  }

  @override
  String onDateAtTime(String date, String time) {
    return '$date at $time';
  }

  @override
  String get noBreaksScheduled => 'No breaks scheduled';

  @override
  String pausedUntil(String time) {
    return 'Paused until $time';
  }

  @override
  String get startNow => 'Start break now';

  @override
  String get pause => 'Pause';

  @override
  String get pause30min => '30 minutes';

  @override
  String get pause1h => '1 hour';

  @override
  String get resume => 'Resume';

  @override
  String get todaySummary => 'Today';

  @override
  String get breakActiveTitle => 'Active break';

  @override
  String get breakMicroTitle => '20-20-20 break';

  @override
  String snooze(int minutes) {
    return 'Snooze $minutes min';
  }

  @override
  String get skip => 'Skip';

  @override
  String get tipLookFar => 'Look at something about 6 m (20 ft) away.';

  @override
  String get tipBlink => 'Blink slowly ten times.';

  @override
  String get tipCloseEyes => 'Close your eyes and relax your face.';

  @override
  String get tipStretch => 'Stand up and stretch your arms and back.';

  @override
  String get tipWalk => 'Take a short walk.';

  @override
  String get tipNeck => 'Roll your shoulders and gently turn your neck.';

  @override
  String get tipWater => 'Drink some water.';

  @override
  String get historyEmpty => 'No breaks recorded on this day.';

  @override
  String get historyDay => 'Day';

  @override
  String get historyWeek => 'Week';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get thisWeek => 'This week';

  @override
  String get weekEmpty => 'No active breaks recorded this week.';

  @override
  String weekPercent(int percent) {
    return '$percent%';
  }

  @override
  String weekRested(int rested, int total) {
    return '$rested of $total breaks';
  }

  @override
  String weekVsPrevious(String change) {
    return 'Compared with the week before: $change';
  }

  @override
  String weekVsSameDays(String change) {
    return 'Compared with the same days last week: $change';
  }

  @override
  String weekMore(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points more',
      one: '1 point more',
    );
    return '$_temp0';
  }

  @override
  String weekLess(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points less',
      one: '1 point less',
    );
    return '$_temp0';
  }

  @override
  String get weekSame => 'the same';

  @override
  String get weekKeyRested => 'Rested';

  @override
  String get weekKeyLost => 'Lost';

  @override
  String weekDayCount(int rested, int total) {
    return '$rested of $total';
  }

  @override
  String get weekDayNone => 'no active breaks';

  @override
  String get weekNoneLost => 'None lost.';

  @override
  String weekLostAt(String outcome, String time) {
    return '$outcome at $time';
  }

  @override
  String weekSnoozes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You snoozed a break $count times.',
      one: 'You snoozed a break once.',
    );
    return '$_temp0';
  }

  @override
  String weekLostHours(String from, String to) {
    return 'Most of the ones you lost were between $from and $to.';
  }

  @override
  String weekMicro(int rested, int total) {
    return '20-20-20 breaks: $rested of $total.';
  }

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get outcomeCompleted => 'Completed';

  @override
  String get outcomeSnoozed => 'Snoozed';

  @override
  String get outcomeSkipped => 'Skipped';

  @override
  String get outcomeInterrupted => 'Interrupted';

  @override
  String get outcomeAway => 'Away';

  @override
  String get settingsActiveBreak => 'Active break';

  @override
  String settingsEvery(int minutes) {
    return 'Every $minutes min';
  }

  @override
  String settingsFor(int minutes) {
    return 'For $minutes min';
  }

  @override
  String get settingsMicroBreak => '20-20-20 micro break';

  @override
  String get settingsMicroSubtitle => 'Every 20 min, look 6 m away for 20 s';

  @override
  String get settingsLimitHours => 'Limit to a schedule';

  @override
  String get settingsLimitHoursSubtitle => 'Only remind between these hours';

  @override
  String get settingsWaitBusy => 'Don\'t interrupt when I\'m busy';

  @override
  String get settingsWaitBusyWindows =>
      'Full-screen app, or microphone or camera in use: the break waits until you finish';

  @override
  String get settingsWaitBusyAndroid =>
      'Do Not Disturb or a call: the break waits until you finish';

  @override
  String get settingsFullScreen => 'Full-screen breaks';

  @override
  String get settingsFullScreenSubtitle =>
      'The break fills the monitor the app is on';

  @override
  String get breakWaiting => 'Waiting until you finish';

  @override
  String get trayBreakWaiting => 'break waiting until you finish';

  @override
  String get settingsStartWithWindows => 'Start with Windows';

  @override
  String get settingsStartWithWindowsSubtitle => 'Starts hidden in the tray';

  @override
  String get trayOpen => 'Open';

  @override
  String get trayPause30min => 'Pause 30 minutes';

  @override
  String get trayPause1h => 'Pause 1 hour';

  @override
  String get trayQuit => 'Quit';

  @override
  String trayNextActiveIn(int minutes) {
    return 'next active break in $minutes min';
  }

  @override
  String trayNextMicroIn(int minutes) {
    return 'next 20-20-20 break in $minutes min';
  }

  @override
  String get notificationBody => 'Time to rest your eyes.';

  @override
  String get settingsDarkMode => 'Dark mode';

  @override
  String get settingsColor => 'Color';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorRed => 'Red';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorGreen => 'Green';

  @override
  String get settingsStart => 'Start';

  @override
  String get settingsEnd => 'End';

  @override
  String get settingsTimerStyle => 'Break timer style';

  @override
  String get timerStyleClassic => 'Classic';

  @override
  String get timerStyleRetro => 'Retro';

  @override
  String get timerStyleAnalog => 'Analog';

  @override
  String get timerStyleMinimal => 'Minimal';

  @override
  String get alarmChannelName => 'Breaks';

  @override
  String get settingsExactAlarms => 'On-time reminders';

  @override
  String get settingsExactAlarmsOn =>
      'Breaks arrive at their time, even with the app closed';

  @override
  String get settingsExactAlarmsOff =>
      'Breaks may arrive late while the phone saves battery. Tap to allow \"Alarms & reminders\".';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get timerStopped => 'Timer stopped';

  @override
  String get timerStoppedHint =>
      'Press Start to begin counting to your next break.';

  @override
  String get breakOverTitle => 'Break over';

  @override
  String get breakOverBody => 'Well done. You can get back to the screen.';

  @override
  String get breakOverChannelName => 'End of break';

  @override
  String get countdownChannelName => 'Countdown';

  @override
  String get emergencyExit => 'Emergency exit';

  @override
  String get emergencyExitHold => 'Hold to exit';

  @override
  String get emergencyExitHint => 'Hold for 3 seconds';

  @override
  String breakEndsAt(String time) {
    return 'Ends at $time';
  }

  @override
  String get ongoingChannelName => 'Break in progress';

  @override
  String get settingsBlockApps => 'Block apps during breaks';

  @override
  String get settingsBlockAppsOn =>
      'Other apps are covered until the break ends. Hold the emergency exit for 3 s to leave.';

  @override
  String get settingsBlockAppsOff =>
      'Not allowed: you only get notifications. Tap to allow \"Display over other apps\".';

  @override
  String get syncTitle => 'Sync devices';

  @override
  String get syncSignedOut =>
      'Share the countdown, settings and history between your PC and your phone. Tap to sign in with your email.';

  @override
  String syncStatusSynced(String email) {
    return '$email · up to date';
  }

  @override
  String syncStatusSyncing(String email) {
    return '$email · syncing…';
  }

  @override
  String syncStatusFailed(String email) {
    return '$email · no connection, will retry';
  }

  @override
  String get syncSignOut => 'Sign out';

  @override
  String get syncSignInTitle => 'Sign in with your email';

  @override
  String get syncSignInHint =>
      'Use the same email on every device. We send you a code; no password needed.';

  @override
  String get syncEmailLabel => 'Email';

  @override
  String get syncSendCode => 'Send code';

  @override
  String syncCodeSent(String email) {
    return 'We sent a code to $email. Enter it here.';
  }

  @override
  String get syncCodeLabel => 'Code';

  @override
  String get syncVerify => 'Sign in';

  @override
  String get syncChangeEmail => 'Change email';

  @override
  String get syncInvalidEmail => 'Enter a valid email.';

  @override
  String get syncSendFailed =>
      'Couldn\'t send the code. Check your connection and try again.';

  @override
  String get syncWrongCode => 'The code is wrong or has expired.';

  @override
  String get cancel => 'Cancel';

  @override
  String get syncRateLimited =>
      'Too many codes were requested. Wait a few minutes and try again (the server limits emails per hour).';

  @override
  String syncServerError(String message) {
    return 'The server said: $message';
  }

  @override
  String syncUnexpectedError(String message) {
    return 'Something went wrong: $message';
  }

  @override
  String get stateRunning => 'Running';

  @override
  String get statePaused => 'Paused';

  @override
  String get stateStopped => 'Stopped';

  @override
  String get todayNone => 'No breaks yet today';

  @override
  String todayLine(String items) {
    return 'Today: $items';
  }

  @override
  String todayCompleted(int count) {
    return '$count done';
  }

  @override
  String todaySnoozed(int count) {
    return '$count snoozed';
  }

  @override
  String todaySkipped(int count) {
    return '$count skipped';
  }

  @override
  String todayInterrupted(int count) {
    return '$count interrupted';
  }

  @override
  String todayAway(int count) {
    return '$count away from the screen';
  }

  @override
  String timeLeftHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String timeLeftMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String timeLeftSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String timeLeftHoursOnly(int hours) {
    return '$hours h';
  }

  @override
  String get colorSystem => 'System color';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsBreaks => 'Breaks';

  @override
  String settingsBreaksSummary(int every, int minutes) {
    return 'Every $every min, for $minutes min';
  }

  @override
  String get settingsBreaksOff => 'Active break off';

  @override
  String get settingsSchedule => 'Schedule';

  @override
  String get settingsAllDay => 'All day';

  @override
  String settingsHoursRange(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String get settingsDevice => 'This device';

  @override
  String get settingsDeviceSubtitle => 'When to wait and how breaks show';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Same as the device';

  @override
  String get timerStoppedInactive => 'The timer stopped due to inactivity';

  @override
  String get timerStoppedInactiveBody =>
      'This computer was not used for 2 hours.';

  @override
  String get blinkPrepare => 'Blink';

  @override
  String get blinkClose => 'Close';

  @override
  String get blinkSqueeze => 'Squeeze';

  @override
  String get blinkOpen => 'Open';

  @override
  String blinkIntro(int count) {
    return '$count slow, complete blinks.';
  }

  @override
  String get blinkHintSound => 'Follow the sound with your eyes closed.';

  @override
  String get blinkHintVibration =>
      'Follow the vibration with your eyes closed.';

  @override
  String get blinkHintScreen => 'Follow the light of the screen.';

  @override
  String blinkCount(int current, int total) {
    return '$current of $total';
  }

  @override
  String blinkTimeLeft(Object time) {
    return '$time of the break left';
  }

  @override
  String get blinkSkip => 'Skip blinking';

  @override
  String get blinkDone => 'Done. Now stand up and walk a little.';

  @override
  String get settingsGuidedBlink => 'Guided blinking';

  @override
  String get settingsGuidedBlinkSubtitle =>
      'Up to 3 times a day, in breaks of 3 minutes or more. It may relieve dry eyes.';

  @override
  String get settingsBlinkCues => 'Sound and vibration';

  @override
  String get settingsBlinkCuesSubtitle =>
      'To follow the blinking with your eyes closed';

  @override
  String get accountDelete => 'Delete my account';

  @override
  String get accountDeleteTitle => 'Delete your account?';

  @override
  String accountDeleteBody(Object email) {
    return 'The account $email and its data on the server (settings, timer and history) will be deleted. This cannot be undone.';
  }

  @override
  String get accountDeleteKeeps =>
      'Each device keeps its own history, and your devices stop syncing.';

  @override
  String get accountDeleteConfirm => 'Delete';

  @override
  String get accountDeleteFailed =>
      'The account could not be deleted. Check the connection and try again.';

  @override
  String get syncCaptchaWaiting =>
      'Complete the check in the browser. The code is sent right after.';

  @override
  String get syncCaptchaFailed =>
      'The browser check could not be completed. Try again.';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get syncPasswordLabel => 'Password';

  @override
  String syncPasswordHint(String email) {
    return 'Enter the password of the test account $email.';
  }

  @override
  String get syncWrongPassword => 'The password is not correct.';

  @override
  String get syncPasswordWaiting =>
      'Complete the check in the browser. You are signed in right after.';

  @override
  String get syncNoConnection =>
      'The server could not be reached. Check the connection and try again.';
}
