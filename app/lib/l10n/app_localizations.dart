import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt'),
  ];

  /// App name; not translated.
  ///
  /// In en, this message translates to:
  /// **'Off Screen'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @nextActiveBreak.
  ///
  /// In en, this message translates to:
  /// **'Next active break'**
  String get nextActiveBreak;

  /// No description provided for @nextMicroBreak.
  ///
  /// In en, this message translates to:
  /// **'Next 20-20-20 break'**
  String get nextMicroBreak;

  /// No description provided for @atTime.
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String atTime(String time);

  /// No description provided for @tomorrowAtTime.
  ///
  /// In en, this message translates to:
  /// **'tomorrow at {time}'**
  String tomorrowAtTime(String time);

  /// No description provided for @onDateAtTime.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String onDateAtTime(String date, String time);

  /// No description provided for @noBreaksScheduled.
  ///
  /// In en, this message translates to:
  /// **'No breaks scheduled'**
  String get noBreaksScheduled;

  /// No description provided for @pausedUntil.
  ///
  /// In en, this message translates to:
  /// **'Paused until {time}'**
  String pausedUntil(String time);

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'Start break now'**
  String get startNow;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @pause30min.
  ///
  /// In en, this message translates to:
  /// **'30 minutes'**
  String get pause30min;

  /// No description provided for @pause1h.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get pause1h;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @todaySummary.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todaySummary;

  /// No description provided for @breakActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Active break'**
  String get breakActiveTitle;

  /// No description provided for @breakMicroTitle.
  ///
  /// In en, this message translates to:
  /// **'20-20-20 break'**
  String get breakMicroTitle;

  /// No description provided for @snooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze {minutes} min'**
  String snooze(int minutes);

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @tipLookFar.
  ///
  /// In en, this message translates to:
  /// **'Look at something about 6 m (20 ft) away.'**
  String get tipLookFar;

  /// No description provided for @tipBlink.
  ///
  /// In en, this message translates to:
  /// **'Blink slowly ten times.'**
  String get tipBlink;

  /// No description provided for @tipCloseEyes.
  ///
  /// In en, this message translates to:
  /// **'Close your eyes and relax your face.'**
  String get tipCloseEyes;

  /// No description provided for @tipStretch.
  ///
  /// In en, this message translates to:
  /// **'Stand up and stretch your arms and back.'**
  String get tipStretch;

  /// No description provided for @tipWalk.
  ///
  /// In en, this message translates to:
  /// **'Take a short walk.'**
  String get tipWalk;

  /// No description provided for @tipNeck.
  ///
  /// In en, this message translates to:
  /// **'Roll your shoulders and gently turn your neck.'**
  String get tipNeck;

  /// No description provided for @tipWater.
  ///
  /// In en, this message translates to:
  /// **'Drink some water.'**
  String get tipWater;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No breaks recorded on this day.'**
  String get historyEmpty;

  /// No description provided for @historyDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get historyDay;

  /// No description provided for @historyWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get historyWeek;

  /// No description provided for @previousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @weekEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active breaks recorded this week.'**
  String get weekEmpty;

  /// No description provided for @weekPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String weekPercent(int percent);

  /// No description provided for @weekRested.
  ///
  /// In en, this message translates to:
  /// **'{rested} of {total} breaks'**
  String weekRested(int rested, int total);

  /// No description provided for @weekVsPrevious.
  ///
  /// In en, this message translates to:
  /// **'Compared with the week before: {change}'**
  String weekVsPrevious(String change);

  /// No description provided for @weekVsSameDays.
  ///
  /// In en, this message translates to:
  /// **'Compared with the same days last week: {change}'**
  String weekVsSameDays(String change);

  /// No description provided for @weekMore.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 point more} other{{points} points more}}'**
  String weekMore(int points);

  /// No description provided for @weekLess.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 point less} other{{points} points less}}'**
  String weekLess(int points);

  /// No description provided for @weekSame.
  ///
  /// In en, this message translates to:
  /// **'the same'**
  String get weekSame;

  /// No description provided for @weekKeyRested.
  ///
  /// In en, this message translates to:
  /// **'Rested'**
  String get weekKeyRested;

  /// No description provided for @weekKeyLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get weekKeyLost;

  /// No description provided for @weekDayCount.
  ///
  /// In en, this message translates to:
  /// **'{rested} of {total}'**
  String weekDayCount(int rested, int total);

  /// No description provided for @weekDayNone.
  ///
  /// In en, this message translates to:
  /// **'no active breaks'**
  String get weekDayNone;

  /// No description provided for @weekNoneLost.
  ///
  /// In en, this message translates to:
  /// **'None lost.'**
  String get weekNoneLost;

  /// No description provided for @weekLostAt.
  ///
  /// In en, this message translates to:
  /// **'{outcome} at {time}'**
  String weekLostAt(String outcome, String time);

  /// No description provided for @weekSnoozes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You snoozed a break once.} other{You snoozed a break {count} times.}}'**
  String weekSnoozes(int count);

  /// No description provided for @weekLostHours.
  ///
  /// In en, this message translates to:
  /// **'Most of the ones you lost were between {from} and {to}.'**
  String weekLostHours(String from, String to);

  /// No description provided for @weekMicro.
  ///
  /// In en, this message translates to:
  /// **'20-20-20 breaks: {rested} of {total}.'**
  String weekMicro(int rested, int total);

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @outcomeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get outcomeCompleted;

  /// No description provided for @outcomeSnoozed.
  ///
  /// In en, this message translates to:
  /// **'Snoozed'**
  String get outcomeSnoozed;

  /// No description provided for @outcomeSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get outcomeSkipped;

  /// No description provided for @outcomeInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Interrupted'**
  String get outcomeInterrupted;

  /// No description provided for @outcomeAway.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get outcomeAway;

  /// No description provided for @settingsActiveBreak.
  ///
  /// In en, this message translates to:
  /// **'Active break'**
  String get settingsActiveBreak;

  /// No description provided for @settingsEvery.
  ///
  /// In en, this message translates to:
  /// **'Every {minutes} min'**
  String settingsEvery(int minutes);

  /// No description provided for @settingsFor.
  ///
  /// In en, this message translates to:
  /// **'For {minutes} min'**
  String settingsFor(int minutes);

  /// No description provided for @settingsMicroBreak.
  ///
  /// In en, this message translates to:
  /// **'20-20-20 micro break'**
  String get settingsMicroBreak;

  /// No description provided for @settingsMicroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every 20 min, look 6 m away for 20 s'**
  String get settingsMicroSubtitle;

  /// No description provided for @settingsLimitHours.
  ///
  /// In en, this message translates to:
  /// **'Limit to a schedule'**
  String get settingsLimitHours;

  /// No description provided for @settingsLimitHoursSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only remind between these hours'**
  String get settingsLimitHoursSubtitle;

  /// No description provided for @settingsWaitBusy.
  ///
  /// In en, this message translates to:
  /// **'Don\'t interrupt when I\'m busy'**
  String get settingsWaitBusy;

  /// No description provided for @settingsWaitBusyWindows.
  ///
  /// In en, this message translates to:
  /// **'Full-screen app, or microphone or camera in use: the break waits until you finish'**
  String get settingsWaitBusyWindows;

  /// No description provided for @settingsWaitBusyAndroid.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb or a call: the break waits until you finish'**
  String get settingsWaitBusyAndroid;

  /// No description provided for @settingsFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full-screen breaks'**
  String get settingsFullScreen;

  /// No description provided for @settingsFullScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The break fills the monitor the app is on'**
  String get settingsFullScreenSubtitle;

  /// No description provided for @breakWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting until you finish'**
  String get breakWaiting;

  /// No description provided for @trayBreakWaiting.
  ///
  /// In en, this message translates to:
  /// **'break waiting until you finish'**
  String get trayBreakWaiting;

  /// No description provided for @settingsStartWithWindows.
  ///
  /// In en, this message translates to:
  /// **'Start with Windows'**
  String get settingsStartWithWindows;

  /// No description provided for @settingsStartWithWindowsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Starts hidden in the tray'**
  String get settingsStartWithWindowsSubtitle;

  /// No description provided for @trayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get trayOpen;

  /// No description provided for @trayPause30min.
  ///
  /// In en, this message translates to:
  /// **'Pause 30 minutes'**
  String get trayPause30min;

  /// No description provided for @trayPause1h.
  ///
  /// In en, this message translates to:
  /// **'Pause 1 hour'**
  String get trayPause1h;

  /// No description provided for @trayQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get trayQuit;

  /// No description provided for @trayNextActiveIn.
  ///
  /// In en, this message translates to:
  /// **'next active break in {minutes} min'**
  String trayNextActiveIn(int minutes);

  /// No description provided for @trayNextMicroIn.
  ///
  /// In en, this message translates to:
  /// **'next 20-20-20 break in {minutes} min'**
  String trayNextMicroIn(int minutes);

  /// No description provided for @notificationBody.
  ///
  /// In en, this message translates to:
  /// **'Time to rest your eyes.'**
  String get notificationBody;

  /// No description provided for @settingsDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get settingsDarkMode;

  /// No description provided for @settingsColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get settingsColor;

  /// No description provided for @colorTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get colorTeal;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get colorIndigo;

  /// No description provided for @colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorPurple;

  /// No description provided for @colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorPink;

  /// No description provided for @colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// No description provided for @colorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorOrange;

  /// No description provided for @colorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colorYellow;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @settingsStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get settingsStart;

  /// No description provided for @settingsEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get settingsEnd;

  /// No description provided for @settingsTimerStyle.
  ///
  /// In en, this message translates to:
  /// **'Break timer style'**
  String get settingsTimerStyle;

  /// No description provided for @timerStyleClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get timerStyleClassic;

  /// No description provided for @timerStyleRetro.
  ///
  /// In en, this message translates to:
  /// **'Retro'**
  String get timerStyleRetro;

  /// No description provided for @timerStyleAnalog.
  ///
  /// In en, this message translates to:
  /// **'Analog'**
  String get timerStyleAnalog;

  /// No description provided for @timerStyleMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get timerStyleMinimal;

  /// No description provided for @alarmChannelName.
  ///
  /// In en, this message translates to:
  /// **'Breaks'**
  String get alarmChannelName;

  /// No description provided for @settingsExactAlarms.
  ///
  /// In en, this message translates to:
  /// **'On-time reminders'**
  String get settingsExactAlarms;

  /// No description provided for @settingsExactAlarmsOn.
  ///
  /// In en, this message translates to:
  /// **'Breaks arrive at their time, even with the app closed'**
  String get settingsExactAlarmsOn;

  /// No description provided for @settingsExactAlarmsOff.
  ///
  /// In en, this message translates to:
  /// **'Breaks may arrive late while the phone saves battery. Tap to allow \"Alarms & reminders\".'**
  String get settingsExactAlarmsOff;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @timerStopped.
  ///
  /// In en, this message translates to:
  /// **'Timer stopped'**
  String get timerStopped;

  /// No description provided for @timerStoppedHint.
  ///
  /// In en, this message translates to:
  /// **'Press Start to begin counting to your next break.'**
  String get timerStoppedHint;

  /// No description provided for @breakOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Break over'**
  String get breakOverTitle;

  /// No description provided for @breakOverBody.
  ///
  /// In en, this message translates to:
  /// **'Well done. You can get back to the screen.'**
  String get breakOverBody;

  /// No description provided for @breakOverChannelName.
  ///
  /// In en, this message translates to:
  /// **'End of break'**
  String get breakOverChannelName;

  /// No description provided for @countdownChannelName.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get countdownChannelName;

  /// No description provided for @emergencyExit.
  ///
  /// In en, this message translates to:
  /// **'Emergency exit'**
  String get emergencyExit;

  /// No description provided for @emergencyExitHold.
  ///
  /// In en, this message translates to:
  /// **'Hold to exit'**
  String get emergencyExitHold;

  /// No description provided for @emergencyExitHint.
  ///
  /// In en, this message translates to:
  /// **'Hold for 3 seconds'**
  String get emergencyExitHint;

  /// No description provided for @breakEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends at {time}'**
  String breakEndsAt(String time);

  /// No description provided for @ongoingChannelName.
  ///
  /// In en, this message translates to:
  /// **'Break in progress'**
  String get ongoingChannelName;

  /// No description provided for @settingsBlockApps.
  ///
  /// In en, this message translates to:
  /// **'Block apps during breaks'**
  String get settingsBlockApps;

  /// No description provided for @settingsBlockAppsOn.
  ///
  /// In en, this message translates to:
  /// **'Other apps are covered until the break ends. Hold the emergency exit for 3 s to leave.'**
  String get settingsBlockAppsOn;

  /// No description provided for @settingsBlockAppsOff.
  ///
  /// In en, this message translates to:
  /// **'Not allowed: you only get notifications. Tap to allow \"Display over other apps\".'**
  String get settingsBlockAppsOff;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync devices'**
  String get syncTitle;

  /// No description provided for @syncSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Share the countdown, settings and history between your PC and your phone. Tap to sign in with your email.'**
  String get syncSignedOut;

  /// No description provided for @syncStatusSynced.
  ///
  /// In en, this message translates to:
  /// **'{email} · up to date'**
  String syncStatusSynced(String email);

  /// No description provided for @syncStatusSyncing.
  ///
  /// In en, this message translates to:
  /// **'{email} · syncing…'**
  String syncStatusSyncing(String email);

  /// No description provided for @syncStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'{email} · no connection, will retry'**
  String syncStatusFailed(String email);

  /// No description provided for @syncSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get syncSignOut;

  /// No description provided for @syncSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email'**
  String get syncSignInTitle;

  /// No description provided for @syncSignInHint.
  ///
  /// In en, this message translates to:
  /// **'Use the same email on every device. We send you a code; no password needed.'**
  String get syncSignInHint;

  /// No description provided for @syncEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get syncEmailLabel;

  /// No description provided for @syncSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get syncSendCode;

  /// No description provided for @syncCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {email}. Enter it here.'**
  String syncCodeSent(String email);

  /// No description provided for @syncCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get syncCodeLabel;

  /// No description provided for @syncVerify.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get syncVerify;

  /// No description provided for @syncChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get syncChangeEmail;

  /// No description provided for @syncInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email.'**
  String get syncInvalidEmail;

  /// No description provided for @syncSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the code. Check your connection and try again.'**
  String get syncSendFailed;

  /// No description provided for @syncWrongCode.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired.'**
  String get syncWrongCode;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @syncRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many codes were requested. Wait a few minutes and try again (the server limits emails per hour).'**
  String get syncRateLimited;

  /// No description provided for @syncServerError.
  ///
  /// In en, this message translates to:
  /// **'The server said: {message}'**
  String syncServerError(String message);

  /// No description provided for @syncUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {message}'**
  String syncUnexpectedError(String message);

  /// No description provided for @stateRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get stateRunning;

  /// No description provided for @statePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statePaused;

  /// No description provided for @stateStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get stateStopped;

  /// No description provided for @todayNone.
  ///
  /// In en, this message translates to:
  /// **'No breaks yet today'**
  String get todayNone;

  /// No description provided for @todayLine.
  ///
  /// In en, this message translates to:
  /// **'Today: {items}'**
  String todayLine(String items);

  /// No description provided for @todayCompleted.
  ///
  /// In en, this message translates to:
  /// **'{count} done'**
  String todayCompleted(int count);

  /// No description provided for @todaySnoozed.
  ///
  /// In en, this message translates to:
  /// **'{count} snoozed'**
  String todaySnoozed(int count);

  /// No description provided for @todaySkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped'**
  String todaySkipped(int count);

  /// No description provided for @todayInterrupted.
  ///
  /// In en, this message translates to:
  /// **'{count} interrupted'**
  String todayInterrupted(int count);

  /// No description provided for @todayAway.
  ///
  /// In en, this message translates to:
  /// **'{count} away from the screen'**
  String todayAway(int count);

  /// Time left until the next break on Home.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String timeLeftHours(int hours, int minutes);

  /// Time left until the next break on Home.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String timeLeftMinutes(int minutes);

  /// Time left until the next break on Home.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String timeLeftSeconds(int seconds);

  /// Time left until the next break on Home, whole hours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String timeLeftHoursOnly(int hours);

  /// No description provided for @colorSystem.
  ///
  /// In en, this message translates to:
  /// **'System color'**
  String get colorSystem;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsBreaks.
  ///
  /// In en, this message translates to:
  /// **'Breaks'**
  String get settingsBreaks;

  /// No description provided for @settingsBreaksSummary.
  ///
  /// In en, this message translates to:
  /// **'Every {every} min, for {minutes} min'**
  String settingsBreaksSummary(int every, int minutes);

  /// No description provided for @settingsBreaksOff.
  ///
  /// In en, this message translates to:
  /// **'Active break off'**
  String get settingsBreaksOff;

  /// No description provided for @settingsSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get settingsSchedule;

  /// No description provided for @settingsAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get settingsAllDay;

  /// No description provided for @settingsHoursRange.
  ///
  /// In en, this message translates to:
  /// **'From {start} to {end}'**
  String settingsHoursRange(String start, String end);

  /// No description provided for @settingsDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get settingsDevice;

  /// No description provided for @settingsDeviceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When to wait and how breaks show'**
  String get settingsDeviceSubtitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as the device'**
  String get languageSystem;

  /// No description provided for @timerStoppedInactive.
  ///
  /// In en, this message translates to:
  /// **'The timer stopped due to inactivity'**
  String get timerStoppedInactive;

  /// No description provided for @timerStoppedInactiveBody.
  ///
  /// In en, this message translates to:
  /// **'This computer was not used for 2 hours.'**
  String get timerStoppedInactiveBody;

  /// No description provided for @blinkPrepare.
  ///
  /// In en, this message translates to:
  /// **'Blink'**
  String get blinkPrepare;

  /// No description provided for @blinkClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get blinkClose;

  /// No description provided for @blinkSqueeze.
  ///
  /// In en, this message translates to:
  /// **'Squeeze'**
  String get blinkSqueeze;

  /// No description provided for @blinkOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get blinkOpen;

  /// No description provided for @blinkIntro.
  ///
  /// In en, this message translates to:
  /// **'{count} slow, complete blinks.'**
  String blinkIntro(int count);

  /// No description provided for @blinkHintSound.
  ///
  /// In en, this message translates to:
  /// **'Follow the sound with your eyes closed.'**
  String get blinkHintSound;

  /// No description provided for @blinkHintVibration.
  ///
  /// In en, this message translates to:
  /// **'Follow the vibration with your eyes closed.'**
  String get blinkHintVibration;

  /// No description provided for @blinkHintScreen.
  ///
  /// In en, this message translates to:
  /// **'Follow the light of the screen.'**
  String get blinkHintScreen;

  /// No description provided for @blinkCount.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String blinkCount(int current, int total);

  /// No description provided for @blinkTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} of the break left'**
  String blinkTimeLeft(Object time);

  /// No description provided for @blinkSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip blinking'**
  String get blinkSkip;

  /// No description provided for @blinkDone.
  ///
  /// In en, this message translates to:
  /// **'Done. Now stand up and walk a little.'**
  String get blinkDone;

  /// No description provided for @settingsGuidedBlink.
  ///
  /// In en, this message translates to:
  /// **'Guided blinking'**
  String get settingsGuidedBlink;

  /// No description provided for @settingsGuidedBlinkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 times a day, in breaks of 3 minutes or more. It may relieve dry eyes.'**
  String get settingsGuidedBlinkSubtitle;

  /// No description provided for @settingsBlinkCues.
  ///
  /// In en, this message translates to:
  /// **'Sound and vibration'**
  String get settingsBlinkCues;

  /// No description provided for @settingsBlinkCuesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'To follow the blinking with your eyes closed'**
  String get settingsBlinkCuesSubtitle;

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get accountDelete;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The account {email} and its data on the server (settings, timer and history) will be deleted. This cannot be undone.'**
  String accountDeleteBody(Object email);

  /// No description provided for @accountDeleteKeeps.
  ///
  /// In en, this message translates to:
  /// **'Each device keeps its own history, and your devices stop syncing.'**
  String get accountDeleteKeeps;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get accountDeleteConfirm;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'The account could not be deleted. Check the connection and try again.'**
  String get accountDeleteFailed;

  /// No description provided for @syncCaptchaWaiting.
  ///
  /// In en, this message translates to:
  /// **'Complete the check in the browser. The code is sent right after.'**
  String get syncCaptchaWaiting;

  /// No description provided for @syncCaptchaFailed.
  ///
  /// In en, this message translates to:
  /// **'The browser check could not be completed. Try again.'**
  String get syncCaptchaFailed;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// No description provided for @syncPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get syncPasswordLabel;

  /// No description provided for @syncPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the password of the test account {email}.'**
  String syncPasswordHint(String email);

  /// No description provided for @syncWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is not correct.'**
  String get syncWrongPassword;

  /// No description provided for @syncPasswordWaiting.
  ///
  /// In en, this message translates to:
  /// **'Complete the check in the browser. You are signed in right after.'**
  String get syncPasswordWaiting;

  /// No description provided for @syncNoConnection.
  ///
  /// In en, this message translates to:
  /// **'The server could not be reached. Check the connection and try again.'**
  String get syncNoConnection;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'pt',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
