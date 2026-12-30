// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Off Screen';

  @override
  String get navHome => 'Start';

  @override
  String get navHistory => 'Verlauf';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get nextActiveBreak => 'Nächste aktive Pause';

  @override
  String get nextMicroBreak => 'Nächste 20-20-20-Pause';

  @override
  String atTime(String time) {
    return 'um $time';
  }

  @override
  String tomorrowAtTime(String time) {
    return 'morgen um $time';
  }

  @override
  String onDateAtTime(String date, String time) {
    return 'am $date um $time';
  }

  @override
  String get noBreaksScheduled => 'Keine Pausen geplant';

  @override
  String pausedUntil(String time) {
    return 'Pausiert bis $time';
  }

  @override
  String get startNow => 'Pause jetzt starten';

  @override
  String get pause => 'Pausieren';

  @override
  String get pause30min => '30 Minuten';

  @override
  String get pause1h => '1 Stunde';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get todaySummary => 'Heute';

  @override
  String get breakActiveTitle => 'Aktive Pause';

  @override
  String get breakMicroTitle => '20-20-20-Pause';

  @override
  String snooze(int minutes) {
    return '$minutes Min. verschieben';
  }

  @override
  String get skip => 'Überspringen';

  @override
  String get tipLookFar => 'Schau auf etwas in etwa 6 Metern Entfernung.';

  @override
  String get tipBlink => 'Blinzle zehnmal langsam.';

  @override
  String get tipCloseEyes => 'Schließ die Augen und entspanne das Gesicht.';

  @override
  String get tipStretch => 'Steh auf und strecke Arme und Rücken.';

  @override
  String get tipWalk => 'Geh ein paar Schritte.';

  @override
  String get tipNeck => 'Kreise die Schultern und dreh sanft den Nacken.';

  @override
  String get tipWater => 'Trink etwas Wasser.';

  @override
  String get historyEmpty => 'An diesem Tag sind keine Pausen erfasst.';

  @override
  String get historyDay => 'Tag';

  @override
  String get historyWeek => 'Woche';

  @override
  String get previousWeek => 'Vorherige Woche';

  @override
  String get nextWeek => 'Nächste Woche';

  @override
  String get thisWeek => 'Diese Woche';

  @override
  String get weekEmpty => 'In dieser Woche sind keine aktiven Pausen erfasst.';

  @override
  String weekPercent(int percent) {
    return '$percent %';
  }

  @override
  String weekRested(int rested, int total) {
    return '$rested von $total Pausen';
  }

  @override
  String weekVsPrevious(String change) {
    return 'Im Vergleich zur Vorwoche: $change';
  }

  @override
  String weekVsSameDays(String change) {
    return 'Im Vergleich zu denselben Tagen der letzten Woche: $change';
  }

  @override
  String weekMore(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points Punkte mehr',
      one: '1 Punkt mehr',
    );
    return '$_temp0';
  }

  @override
  String weekLess(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points Punkte weniger',
      one: '1 Punkt weniger',
    );
    return '$_temp0';
  }

  @override
  String get weekSame => 'gleich';

  @override
  String get weekKeyRested => 'Ausgeruht';

  @override
  String get weekKeyLost => 'Verpasst';

  @override
  String weekDayCount(int rested, int total) {
    return '$rested von $total';
  }

  @override
  String get weekDayNone => 'keine aktiven Pausen';

  @override
  String get weekNoneLost => 'Keine verpasst.';

  @override
  String weekLostAt(String outcome, String time) {
    return '$outcome um $time';
  }

  @override
  String weekSnoozes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du hast $count-mal eine Pause verschoben.',
      one: 'Du hast 1-mal eine Pause verschoben.',
    );
    return '$_temp0';
  }

  @override
  String weekLostHours(String from, String to) {
    return 'Die meisten verpassten Pausen lagen zwischen $from und $to.';
  }

  @override
  String weekMicro(int rested, int total) {
    return '20-20-20-Pausen: $rested von $total.';
  }

  @override
  String get previousDay => 'Vorheriger Tag';

  @override
  String get nextDay => 'Nächster Tag';

  @override
  String get outcomeCompleted => 'Erledigt';

  @override
  String get outcomeSnoozed => 'Verschoben';

  @override
  String get outcomeSkipped => 'Übersprungen';

  @override
  String get outcomeInterrupted => 'Abgebrochen';

  @override
  String get outcomeAway => 'Abwesend';

  @override
  String get settingsActiveBreak => 'Aktive Pause';

  @override
  String settingsEvery(int minutes) {
    return 'Alle $minutes Min.';
  }

  @override
  String settingsFor(int minutes) {
    return '$minutes Min. lang';
  }

  @override
  String get settingsMicroBreak => '20-20-20-Mikropause';

  @override
  String get settingsMicroSubtitle => 'Alle 20 Min. 20 s lang 6 m weit schauen';

  @override
  String get settingsLimitHours => 'Auf einen Zeitraum begrenzen';

  @override
  String get settingsLimitHoursSubtitle =>
      'Nur zwischen diesen Zeiten erinnern';

  @override
  String get settingsWaitBusy => 'Nicht stören, wenn ich beschäftigt bin';

  @override
  String get settingsWaitBusyWindows =>
      'Vollbild-App oder Mikrofon oder Kamera in Benutzung: Die Pause wartet, bis du fertig bist';

  @override
  String get settingsWaitBusyAndroid =>
      '„Bitte nicht stören“ oder ein Anruf: Die Pause wartet, bis du fertig bist';

  @override
  String get settingsFullScreen => 'Pause im Vollbild';

  @override
  String get settingsFullScreenSubtitle =>
      'Die Pause füllt den Bildschirm, auf dem die App ist';

  @override
  String get breakWaiting => 'Wartet, bis du fertig bist';

  @override
  String get trayBreakWaiting => 'Pause wartet, bis du fertig bist';

  @override
  String get settingsStartWithWindows => 'Mit Windows starten';

  @override
  String get settingsStartWithWindowsSubtitle =>
      'Startet ausgeblendet im Infobereich';

  @override
  String get trayOpen => 'Öffnen';

  @override
  String get trayPause30min => '30 Minuten pausieren';

  @override
  String get trayPause1h => '1 Stunde pausieren';

  @override
  String get trayQuit => 'Beenden';

  @override
  String trayNextActiveIn(int minutes) {
    return 'nächste aktive Pause in $minutes Min.';
  }

  @override
  String trayNextMicroIn(int minutes) {
    return 'nächste 20-20-20-Pause in $minutes Min.';
  }

  @override
  String get notificationBody => 'Zeit, deine Augen auszuruhen.';

  @override
  String get settingsDarkMode => 'Dunkler Modus';

  @override
  String get settingsColor => 'Farbe';

  @override
  String get colorTeal => 'Blaugrün';

  @override
  String get colorBlue => 'Blau';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorPurple => 'Violett';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorRed => 'Rot';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorYellow => 'Gelb';

  @override
  String get colorGreen => 'Grün';

  @override
  String get settingsStart => 'Beginn';

  @override
  String get settingsEnd => 'Ende';

  @override
  String get settingsTimerStyle => 'Timer-Stil';

  @override
  String get timerStyleClassic => 'Klassisch';

  @override
  String get timerStyleRetro => 'Retro';

  @override
  String get timerStyleAnalog => 'Analog';

  @override
  String get timerStyleMinimal => 'Minimal';

  @override
  String get alarmChannelName => 'Pausen';

  @override
  String get settingsExactAlarms => 'Pünktliche Erinnerungen';

  @override
  String get settingsExactAlarmsOn =>
      'Pausen kommen pünktlich, auch wenn die App geschlossen ist';

  @override
  String get settingsExactAlarmsOff =>
      'Pausen können sich verspäten, wenn das Handy Akku spart. Tippe, um „Wecker und Erinnerungen“ zu erlauben.';

  @override
  String get start => 'Starten';

  @override
  String get stop => 'Stoppen';

  @override
  String get timerStopped => 'Timer gestoppt';

  @override
  String get timerStoppedHint =>
      'Drück auf Starten, um bis zur nächsten Pause zu zählen.';

  @override
  String get breakOverTitle => 'Pause beendet';

  @override
  String get breakOverBody =>
      'Gut gemacht. Du kannst zum Bildschirm zurückkehren.';

  @override
  String get breakOverChannelName => 'Ende der Pause';

  @override
  String get countdownChannelName => 'Countdown';

  @override
  String get emergencyExit => 'Notausgang';

  @override
  String get emergencyExitHold => 'Zum Beenden halten';

  @override
  String get emergencyExitHint => '3 Sekunden gedrückt halten';

  @override
  String breakEndsAt(String time) {
    return 'Endet um $time';
  }

  @override
  String get ongoingChannelName => 'Laufende Pause';

  @override
  String get settingsBlockApps => 'Apps während der Pause sperren';

  @override
  String get settingsBlockAppsOn =>
      'Andere Apps sind verdeckt, bis die Pause endet. Halte den Notausgang 3 s gedrückt, um sie zu verlassen.';

  @override
  String get settingsBlockAppsOff =>
      'Nicht erlaubt: Du bekommst nur Benachrichtigungen. Tippe, um „Über anderen Apps einblenden“ zu erlauben.';

  @override
  String get syncTitle => 'Geräte synchronisieren';

  @override
  String get syncSignedOut =>
      'Teile Timer, Einstellungen und Verlauf zwischen PC und Handy. Tippe, um dich mit deiner E-Mail anzumelden.';

  @override
  String syncStatusSynced(String email) {
    return '$email · aktuell';
  }

  @override
  String syncStatusSyncing(String email) {
    return '$email · wird synchronisiert…';
  }

  @override
  String syncStatusFailed(String email) {
    return '$email · keine Verbindung, neuer Versuch folgt';
  }

  @override
  String get syncSignOut => 'Abmelden';

  @override
  String get syncSignInTitle => 'Mit deiner E-Mail anmelden';

  @override
  String get syncSignInHint =>
      'Nutze auf allen Geräten dieselbe E-Mail. Wir senden dir einen Code; ein Passwort ist nicht nötig.';

  @override
  String get syncEmailLabel => 'E-Mail';

  @override
  String get syncSendCode => 'Code senden';

  @override
  String syncCodeSent(String email) {
    return 'Wir haben einen Code an $email gesendet. Gib ihn hier ein.';
  }

  @override
  String get syncCodeLabel => 'Code';

  @override
  String get syncVerify => 'Anmelden';

  @override
  String get syncChangeEmail => 'E-Mail ändern';

  @override
  String get syncInvalidEmail => 'Gib eine gültige E-Mail ein.';

  @override
  String get syncSendFailed =>
      'Der Code konnte nicht gesendet werden. Prüfe die Verbindung und versuche es erneut.';

  @override
  String get syncWrongCode => 'Der Code ist falsch oder abgelaufen.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get syncRateLimited =>
      'Es wurden zu viele Codes angefordert. Warte ein paar Minuten und versuche es erneut (der Server begrenzt E-Mails pro Stunde).';

  @override
  String syncServerError(String message) {
    return 'Der Server meldet: $message';
  }

  @override
  String syncUnexpectedError(String message) {
    return 'Etwas ist schiefgelaufen: $message';
  }

  @override
  String get stateRunning => 'Läuft';

  @override
  String get statePaused => 'Pausiert';

  @override
  String get stateStopped => 'Gestoppt';

  @override
  String get todayNone => 'Heute noch keine Pausen';

  @override
  String todayLine(String items) {
    return 'Heute: $items';
  }

  @override
  String todayCompleted(int count) {
    return '$count erledigt';
  }

  @override
  String todaySnoozed(int count) {
    return '$count verschoben';
  }

  @override
  String todaySkipped(int count) {
    return '$count übersprungen';
  }

  @override
  String todayInterrupted(int count) {
    return '$count abgebrochen';
  }

  @override
  String todayAway(int count) {
    return '$count fern vom Bildschirm';
  }

  @override
  String timeLeftHours(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String timeLeftMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String timeLeftSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String timeLeftHoursOnly(int hours) {
    return '$hours Std.';
  }

  @override
  String get colorSystem => 'Systemfarbe';

  @override
  String get settingsTheme => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get settingsBreaks => 'Pausen';

  @override
  String settingsBreaksSummary(int every, int minutes) {
    return 'Alle $every Min., $minutes Min. lang';
  }

  @override
  String get settingsBreaksOff => 'Aktive Pause aus';

  @override
  String get settingsSchedule => 'Zeitplan';

  @override
  String get settingsAllDay => 'Ganztägig';

  @override
  String settingsHoursRange(String start, String end) {
    return 'Von $start bis $end';
  }

  @override
  String get settingsDevice => 'Dieses Gerät';

  @override
  String get settingsDeviceSubtitle =>
      'Wann gewartet wird und wie Pausen erscheinen';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get languageSystem => 'Wie auf dem Gerät';

  @override
  String get timerStoppedInactive =>
      'Der Timer wurde wegen Inaktivität gestoppt';

  @override
  String get timerStoppedInactiveBody =>
      'Dieser Computer wurde 2 Stunden lang nicht benutzt.';

  @override
  String get blinkPrepare => 'Blinzeln';

  @override
  String get blinkClose => 'Schließen';

  @override
  String get blinkSqueeze => 'Zudrücken';

  @override
  String get blinkOpen => 'Öffnen';

  @override
  String blinkIntro(int count) {
    return '$count-mal langsam und vollständig.';
  }

  @override
  String get blinkHintSound => 'Folge dem Ton mit geschlossenen Augen.';

  @override
  String get blinkHintVibration =>
      'Folge der Vibration mit geschlossenen Augen.';

  @override
  String get blinkHintScreen => 'Folge dem Licht des Bildschirms.';

  @override
  String blinkCount(int current, int total) {
    return '$current von $total';
  }

  @override
  String blinkTimeLeft(Object time) {
    return 'Noch $time Pause';
  }

  @override
  String get blinkSkip => 'Übung überspringen';

  @override
  String get blinkDone => 'Fertig. Steh jetzt auf und geh ein paar Schritte.';

  @override
  String get settingsGuidedBlink => 'Geführtes Blinzeln';

  @override
  String get settingsGuidedBlinkSubtitle =>
      'Bis zu 3-mal am Tag, in Pausen ab 3 Minuten. Kann trockene Augen lindern.';

  @override
  String get settingsBlinkCues => 'Ton und Vibration';

  @override
  String get settingsBlinkCuesSubtitle =>
      'Um der Übung mit geschlossenen Augen zu folgen';

  @override
  String get accountDelete => 'Mein Konto löschen';

  @override
  String get accountDeleteTitle => 'Konto löschen?';

  @override
  String accountDeleteBody(Object email) {
    return 'Das Konto $email und seine Daten auf dem Server (Einstellungen, Timer und Verlauf) werden gelöscht. Das lässt sich nicht rückgängig machen.';
  }

  @override
  String get accountDeleteKeeps =>
      'Jedes Gerät behält seinen eigenen Verlauf, und deine Geräte werden nicht mehr synchronisiert.';

  @override
  String get accountDeleteConfirm => 'Löschen';

  @override
  String get accountDeleteFailed =>
      'Das Konto konnte nicht gelöscht werden. Prüfe die Verbindung und versuche es erneut.';

  @override
  String get syncCaptchaWaiting =>
      'Schließe die Prüfung im Browser ab. Danach wird der Code gesendet.';

  @override
  String get syncCaptchaFailed =>
      'Die Prüfung im Browser konnte nicht abgeschlossen werden. Versuche es erneut.';

  @override
  String get settingsPrivacy => 'Datenschutzerklärung';

  @override
  String get syncPasswordLabel => 'Passwort';

  @override
  String syncPasswordHint(String email) {
    return 'Gib das Passwort des Testkontos $email ein.';
  }

  @override
  String get syncWrongPassword => 'Das Passwort ist nicht richtig.';

  @override
  String get syncPasswordWaiting =>
      'Schließe die Prüfung im Browser ab. Danach bist du angemeldet.';

  @override
  String get syncNoConnection =>
      'Der Server ist nicht erreichbar. Prüfe die Verbindung und versuche es erneut.';
}
