// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Off Screen';

  @override
  String get navHome => 'Home';

  @override
  String get navHistory => 'Cronologia';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get nextActiveBreak => 'Prossima pausa attiva';

  @override
  String get nextMicroBreak => 'Prossima pausa 20-20-20';

  @override
  String atTime(String time) {
    return 'alle $time';
  }

  @override
  String tomorrowAtTime(String time) {
    return 'domani alle $time';
  }

  @override
  String onDateAtTime(String date, String time) {
    return 'il $date alle $time';
  }

  @override
  String get noBreaksScheduled => 'Nessuna pausa programmata';

  @override
  String pausedUntil(String time) {
    return 'In pausa fino alle $time';
  }

  @override
  String get startNow => 'Inizia la pausa ora';

  @override
  String get pause => 'Sospendi';

  @override
  String get pause30min => '30 minuti';

  @override
  String get pause1h => '1 ora';

  @override
  String get resume => 'Riprendi';

  @override
  String get todaySummary => 'Oggi';

  @override
  String get breakActiveTitle => 'Pausa attiva';

  @override
  String get breakMicroTitle => 'Pausa 20-20-20';

  @override
  String snooze(int minutes) {
    return 'Rimanda di $minutes min';
  }

  @override
  String get skip => 'Salta';

  @override
  String get tipLookFar => 'Guarda qualcosa a circa 6 metri.';

  @override
  String get tipBlink => 'Sbatti le palpebre lentamente dieci volte.';

  @override
  String get tipCloseEyes => 'Chiudi gli occhi e rilassa il viso.';

  @override
  String get tipStretch => 'Alzati e allunga le braccia e la schiena.';

  @override
  String get tipWalk => 'Fai due passi.';

  @override
  String get tipNeck => 'Ruota le spalle e muovi il collo con delicatezza.';

  @override
  String get tipWater => 'Bevi un po’ d’acqua.';

  @override
  String get historyEmpty => 'Nessuna pausa registrata in questo giorno.';

  @override
  String get historyDay => 'Giorno';

  @override
  String get historyWeek => 'Settimana';

  @override
  String get previousWeek => 'Settimana precedente';

  @override
  String get nextWeek => 'Settimana successiva';

  @override
  String get thisWeek => 'Questa settimana';

  @override
  String get weekEmpty => 'Nessuna pausa attiva registrata questa settimana.';

  @override
  String weekPercent(int percent) {
    return '$percent%';
  }

  @override
  String weekRested(int rested, int total) {
    return '$rested pause su $total';
  }

  @override
  String weekVsPrevious(String change) {
    return 'Rispetto alla settimana precedente: $change';
  }

  @override
  String weekVsSameDays(String change) {
    return 'Rispetto agli stessi giorni della settimana scorsa: $change';
  }

  @override
  String weekMore(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punti in più',
      one: '1 punto in più',
    );
    return '$_temp0';
  }

  @override
  String weekLess(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punti in meno',
      one: '1 punto in meno',
    );
    return '$_temp0';
  }

  @override
  String get weekSame => 'uguale';

  @override
  String get weekKeyRested => 'Riposo fatto';

  @override
  String get weekKeyLost => 'Persa';

  @override
  String weekDayCount(int rested, int total) {
    return '$rested su $total';
  }

  @override
  String get weekDayNone => 'nessuna pausa attiva';

  @override
  String get weekNoneLost => 'Nessuna persa.';

  @override
  String weekLostAt(String outcome, String time) {
    return '$outcome alle $time';
  }

  @override
  String weekSnoozes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hai rimandato una pausa $count volte.',
      one: 'Hai rimandato una pausa 1 volta.',
    );
    return '$_temp0';
  }

  @override
  String weekLostHours(String from, String to) {
    return 'La maggior parte di quelle perse era tra le $from e le $to.';
  }

  @override
  String weekMicro(int rested, int total) {
    return 'Pause 20-20-20: $rested su $total.';
  }

  @override
  String get previousDay => 'Giorno precedente';

  @override
  String get nextDay => 'Giorno successivo';

  @override
  String get outcomeCompleted => 'Fatta';

  @override
  String get outcomeSnoozed => 'Rimandata';

  @override
  String get outcomeSkipped => 'Saltata';

  @override
  String get outcomeInterrupted => 'Interrotta';

  @override
  String get outcomeAway => 'Assente';

  @override
  String get settingsActiveBreak => 'Pausa attiva';

  @override
  String settingsEvery(int minutes) {
    return 'Ogni $minutes min';
  }

  @override
  String settingsFor(int minutes) {
    return 'Per $minutes min';
  }

  @override
  String get settingsMicroBreak => 'Micropausa 20-20-20';

  @override
  String get settingsMicroSubtitle => 'Ogni 20 min guarda a 6 m per 20 s';

  @override
  String get settingsLimitHours => 'Limita a un orario';

  @override
  String get settingsLimitHoursSubtitle => 'Avvisa solo tra questi orari';

  @override
  String get settingsWaitBusy => 'Non interrompere se sono occupato';

  @override
  String get settingsWaitBusyWindows =>
      'App a schermo intero, o microfono o fotocamera in uso: la pausa aspetta che tu finisca';

  @override
  String get settingsWaitBusyAndroid =>
      'Non disturbare o una chiamata: la pausa aspetta che tu finisca';

  @override
  String get settingsFullScreen => 'Pausa a schermo intero';

  @override
  String get settingsFullScreenSubtitle =>
      'La pausa occupa il monitor in cui si trova l’app';

  @override
  String get breakWaiting => 'In attesa che tu finisca';

  @override
  String get trayBreakWaiting => 'pausa in attesa che tu finisca';

  @override
  String get settingsStartWithWindows => 'Avvia con Windows';

  @override
  String get settingsStartWithWindowsSubtitle =>
      'Si avvia nascosta nell’area di notifica';

  @override
  String get trayOpen => 'Apri';

  @override
  String get trayPause30min => 'Sospendi per 30 minuti';

  @override
  String get trayPause1h => 'Sospendi per 1 ora';

  @override
  String get trayQuit => 'Esci';

  @override
  String trayNextActiveIn(int minutes) {
    return 'prossima pausa attiva tra $minutes min';
  }

  @override
  String trayNextMicroIn(int minutes) {
    return 'prossima pausa 20-20-20 tra $minutes min';
  }

  @override
  String get notificationBody => 'È ora di riposare gli occhi.';

  @override
  String get settingsDarkMode => 'Modalità scura';

  @override
  String get settingsColor => 'Colore';

  @override
  String get colorTeal => 'Verde acqua';

  @override
  String get colorBlue => 'Blu';

  @override
  String get colorIndigo => 'Indaco';

  @override
  String get colorPurple => 'Viola';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorRed => 'Rosso';

  @override
  String get colorOrange => 'Arancione';

  @override
  String get colorYellow => 'Giallo';

  @override
  String get colorGreen => 'Verde';

  @override
  String get settingsStart => 'Inizio';

  @override
  String get settingsEnd => 'Fine';

  @override
  String get settingsTimerStyle => 'Stile del timer';

  @override
  String get timerStyleClassic => 'Classico';

  @override
  String get timerStyleRetro => 'Retrò';

  @override
  String get timerStyleAnalog => 'Analogico';

  @override
  String get timerStyleMinimal => 'Minimalista';

  @override
  String get alarmChannelName => 'Pause';

  @override
  String get settingsExactAlarms => 'Avvisi puntuali';

  @override
  String get settingsExactAlarmsOn =>
      'Le pause arrivano all’ora giusta, anche con l’app chiusa';

  @override
  String get settingsExactAlarmsOff =>
      'Le pause possono arrivare in ritardo quando il telefono risparmia batteria. Tocca per consentire \"Sveglie e promemoria\".';

  @override
  String get start => 'Avvia';

  @override
  String get stop => 'Ferma';

  @override
  String get timerStopped => 'Contatore fermo';

  @override
  String get timerStoppedHint =>
      'Premi Avvia per contare fino alla prossima pausa.';

  @override
  String get breakOverTitle => 'Pausa finita';

  @override
  String get breakOverBody => 'Ben fatto. Puoi tornare allo schermo.';

  @override
  String get breakOverChannelName => 'Fine della pausa';

  @override
  String get countdownChannelName => 'Conto alla rovescia';

  @override
  String get emergencyExit => 'Uscita di emergenza';

  @override
  String get emergencyExitHold => 'Tieni premuto per uscire';

  @override
  String get emergencyExitHint => 'Tieni premuto per 3 secondi';

  @override
  String breakEndsAt(String time) {
    return 'Finisce alle $time';
  }

  @override
  String get ongoingChannelName => 'Pausa in corso';

  @override
  String get settingsBlockApps => 'Blocca le app durante la pausa';

  @override
  String get settingsBlockAppsOn =>
      'Le altre app restano coperte fino alla fine della pausa. Tieni premuta l’uscita di emergenza per 3 s per uscire.';

  @override
  String get settingsBlockAppsOff =>
      'Non consentito: ricevi solo notifiche. Tocca per consentire \"Mostra sopra altre app\".';

  @override
  String get syncTitle => 'Sincronizza i dispositivi';

  @override
  String get syncSignedOut =>
      'Condividi contatore, impostazioni e cronologia tra PC e telefono. Tocca per accedere con la tua e-mail.';

  @override
  String syncStatusSynced(String email) {
    return '$email · aggiornato';
  }

  @override
  String syncStatusSyncing(String email) {
    return '$email · sincronizzazione…';
  }

  @override
  String syncStatusFailed(String email) {
    return '$email · nessuna connessione, riproveremo';
  }

  @override
  String get syncSignOut => 'Esci dall’account';

  @override
  String get syncSignInTitle => 'Accedi con la tua e-mail';

  @override
  String get syncSignInHint =>
      'Usa la stessa e-mail su tutti i dispositivi. Ti inviamo un codice; non serve una password.';

  @override
  String get syncEmailLabel => 'E-mail';

  @override
  String get syncSendCode => 'Invia codice';

  @override
  String syncCodeSent(String email) {
    return 'Abbiamo inviato un codice a $email. Inseriscilo qui.';
  }

  @override
  String get syncCodeLabel => 'Codice';

  @override
  String get syncVerify => 'Accedi';

  @override
  String get syncChangeEmail => 'Cambia e-mail';

  @override
  String get syncInvalidEmail => 'Inserisci un’e-mail valida.';

  @override
  String get syncSendFailed =>
      'Impossibile inviare il codice. Controlla la connessione e riprova.';

  @override
  String get syncWrongCode => 'Il codice è errato o scaduto.';

  @override
  String get cancel => 'Annulla';

  @override
  String get syncRateLimited =>
      'Sono stati richiesti troppi codici. Aspetta qualche minuto e riprova (il server limita le e-mail all’ora).';

  @override
  String syncServerError(String message) {
    return 'Il server ha risposto: $message';
  }

  @override
  String syncUnexpectedError(String message) {
    return 'Qualcosa è andato storto: $message';
  }

  @override
  String get stateRunning => 'Attivo';

  @override
  String get statePaused => 'In pausa';

  @override
  String get stateStopped => 'Fermo';

  @override
  String get todayNone => 'Ancora nessuna pausa oggi';

  @override
  String todayLine(String items) {
    return 'Oggi: $items';
  }

  @override
  String todayCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fatte',
      one: '1 fatta',
    );
    return '$_temp0';
  }

  @override
  String todaySnoozed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rimandate',
      one: '1 rimandata',
    );
    return '$_temp0';
  }

  @override
  String todaySkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saltate',
      one: '1 saltata',
    );
    return '$_temp0';
  }

  @override
  String todayInterrupted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interrotte',
      one: '1 interrotta',
    );
    return '$_temp0';
  }

  @override
  String todayAway(int count) {
    return '$count lontano dallo schermo';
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
  String get colorSystem => 'Di sistema';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get settingsBreaks => 'Pause';

  @override
  String settingsBreaksSummary(int every, int minutes) {
    return 'Ogni $every min, per $minutes min';
  }

  @override
  String get settingsBreaksOff => 'Pausa attiva disattivata';

  @override
  String get settingsSchedule => 'Orario';

  @override
  String get settingsAllDay => 'Tutto il giorno';

  @override
  String settingsHoursRange(String start, String end) {
    return 'Dalle $start alle $end';
  }

  @override
  String get settingsDevice => 'Questo dispositivo';

  @override
  String get settingsDeviceSubtitle =>
      'Quando aspettare e come appaiono le pause';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get languageSystem => 'Come sul dispositivo';

  @override
  String get timerStoppedInactive => 'Il contatore si è fermato per inattività';

  @override
  String get timerStoppedInactiveBody =>
      'Questo computer non è stato usato per 2 ore.';

  @override
  String get blinkPrepare => 'Sbatti le palpebre';

  @override
  String get blinkClose => 'Chiudi';

  @override
  String get blinkSqueeze => 'Stringi';

  @override
  String get blinkOpen => 'Apri';

  @override
  String blinkIntro(int count) {
    return '$count ammiccamenti lenti e completi.';
  }

  @override
  String get blinkHintSound => 'Segui il suono a occhi chiusi.';

  @override
  String get blinkHintVibration => 'Segui la vibrazione a occhi chiusi.';

  @override
  String get blinkHintScreen => 'Segui la luce dello schermo.';

  @override
  String blinkCount(int current, int total) {
    return '$current di $total';
  }

  @override
  String blinkTimeLeft(Object time) {
    return 'Ancora $time di pausa';
  }

  @override
  String get blinkSkip => 'Salta l’esercizio';

  @override
  String get blinkDone => 'Fatto. Ora alzati e fai due passi.';

  @override
  String get settingsGuidedBlink => 'Ammiccamento guidato';

  @override
  String get settingsGuidedBlinkSubtitle =>
      'Fino a 3 volte al giorno, nelle pause di almeno 3 minuti. Può alleviare la secchezza degli occhi.';

  @override
  String get settingsBlinkCues => 'Suono e vibrazione';

  @override
  String get settingsBlinkCuesSubtitle =>
      'Per seguire l’esercizio a occhi chiusi';

  @override
  String get accountDelete => 'Elimina il mio account';

  @override
  String get accountDeleteTitle => 'Eliminare il tuo account?';

  @override
  String accountDeleteBody(Object email) {
    return 'L’account $email e i suoi dati sul server (impostazioni, contatore e cronologia) verranno eliminati. L’operazione non si può annullare.';
  }

  @override
  String get accountDeleteKeeps =>
      'Ogni dispositivo conserva la propria cronologia e i tuoi dispositivi non si sincronizzano più.';

  @override
  String get accountDeleteConfirm => 'Elimina';

  @override
  String get accountDeleteFailed =>
      'Impossibile eliminare l’account. Controlla la connessione e riprova.';

  @override
  String get syncCaptchaWaiting =>
      'Completa il controllo nel browser. Subito dopo viene inviato il codice.';

  @override
  String get syncCaptchaFailed =>
      'Non è stato possibile completare il controllo nel browser. Riprova.';

  @override
  String get settingsPrivacy => 'Informativa sulla privacy';

  @override
  String get syncPasswordLabel => 'Password';

  @override
  String syncPasswordHint(String email) {
    return 'Inserisci la password dell’account di prova $email.';
  }

  @override
  String get syncWrongPassword => 'La password non è corretta.';

  @override
  String get syncPasswordWaiting =>
      'Completa il controllo nel browser. Subito dopo accedi all’account.';

  @override
  String get syncNoConnection =>
      'Impossibile raggiungere il server. Controlla la connessione e riprova.';
}
