// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Off Screen';

  @override
  String get navHome => 'Accueil';

  @override
  String get navHistory => 'Historique';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get nextActiveBreak => 'Prochaine pause active';

  @override
  String get nextMicroBreak => 'Prochaine pause 20-20-20';

  @override
  String atTime(String time) {
    return 'à $time';
  }

  @override
  String tomorrowAtTime(String time) {
    return 'demain à $time';
  }

  @override
  String onDateAtTime(String date, String time) {
    return 'le $date à $time';
  }

  @override
  String get noBreaksScheduled => 'Aucune pause prévue';

  @override
  String pausedUntil(String time) {
    return 'En pause jusqu’à $time';
  }

  @override
  String get startNow => 'Commencer la pause';

  @override
  String get pause => 'Suspendre';

  @override
  String get pause30min => '30 minutes';

  @override
  String get pause1h => '1 heure';

  @override
  String get resume => 'Reprendre';

  @override
  String get todaySummary => 'Aujourd’hui';

  @override
  String get breakActiveTitle => 'Pause active';

  @override
  String get breakMicroTitle => 'Pause 20-20-20';

  @override
  String snooze(int minutes) {
    return 'Reporter de $minutes min';
  }

  @override
  String get skip => 'Passer';

  @override
  String get tipLookFar => 'Regardez quelque chose à environ 6 mètres.';

  @override
  String get tipBlink => 'Clignez lentement des yeux dix fois.';

  @override
  String get tipCloseEyes => 'Fermez les yeux et détendez le visage.';

  @override
  String get tipStretch => 'Levez-vous et étirez les bras et le dos.';

  @override
  String get tipWalk => 'Marchez un peu.';

  @override
  String get tipNeck => 'Roulez les épaules et tournez doucement la tête.';

  @override
  String get tipWater => 'Buvez un peu d’eau.';

  @override
  String get historyEmpty => 'Aucune pause enregistrée ce jour-là.';

  @override
  String get historyDay => 'Jour';

  @override
  String get historyWeek => 'Semaine';

  @override
  String get previousWeek => 'Semaine précédente';

  @override
  String get nextWeek => 'Semaine suivante';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String get weekEmpty => 'Aucune pause active enregistrée cette semaine.';

  @override
  String weekPercent(int percent) {
    return '$percent %';
  }

  @override
  String weekRested(int rested, int total) {
    return '$rested pauses sur $total';
  }

  @override
  String weekVsPrevious(String change) {
    return 'Par rapport à la semaine précédente : $change';
  }

  @override
  String weekVsSameDays(String change) {
    return 'Par rapport aux mêmes jours de la semaine dernière : $change';
  }

  @override
  String weekMore(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points de plus',
      one: '1 point de plus',
    );
    return '$_temp0';
  }

  @override
  String weekLess(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points de moins',
      one: '1 point de moins',
    );
    return '$_temp0';
  }

  @override
  String get weekSame => 'identique';

  @override
  String get weekKeyRested => 'Reposé';

  @override
  String get weekKeyLost => 'Manquée';

  @override
  String weekDayCount(int rested, int total) {
    return '$rested sur $total';
  }

  @override
  String get weekDayNone => 'aucune pause active';

  @override
  String get weekNoneLost => 'Aucune manquée.';

  @override
  String weekLostAt(String outcome, String time) {
    return '$outcome à $time';
  }

  @override
  String weekSnoozes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez reporté une pause $count fois.',
      one: 'Vous avez reporté une pause 1 fois.',
    );
    return '$_temp0';
  }

  @override
  String weekLostHours(String from, String to) {
    return 'La plupart des pauses manquées étaient entre $from et $to.';
  }

  @override
  String weekMicro(int rested, int total) {
    return 'Pauses 20-20-20 : $rested sur $total.';
  }

  @override
  String get previousDay => 'Jour précédent';

  @override
  String get nextDay => 'Jour suivant';

  @override
  String get outcomeCompleted => 'Terminée';

  @override
  String get outcomeSnoozed => 'Reportée';

  @override
  String get outcomeSkipped => 'Passée';

  @override
  String get outcomeInterrupted => 'Interrompue';

  @override
  String get outcomeAway => 'Absent';

  @override
  String get settingsActiveBreak => 'Pause active';

  @override
  String settingsEvery(int minutes) {
    return 'Toutes les $minutes min';
  }

  @override
  String settingsFor(int minutes) {
    return 'Pendant $minutes min';
  }

  @override
  String get settingsMicroBreak => 'Micropause 20-20-20';

  @override
  String get settingsMicroSubtitle =>
      'Toutes les 20 min, regardez à 6 m pendant 20 s';

  @override
  String get settingsLimitHours => 'Limiter à un horaire';

  @override
  String get settingsLimitHoursSubtitle =>
      'Prévenir seulement entre ces heures';

  @override
  String get settingsWaitBusy => 'Ne pas interrompre si je suis occupé';

  @override
  String get settingsWaitBusyWindows =>
      'Application en plein écran, micro ou caméra en cours d’utilisation : la pause attend que vous ayez fini';

  @override
  String get settingsWaitBusyAndroid =>
      'Ne pas déranger ou un appel : la pause attend que vous ayez fini';

  @override
  String get settingsFullScreen => 'Pause en plein écran';

  @override
  String get settingsFullScreenSubtitle =>
      'La pause remplit l’écran où se trouve l’application';

  @override
  String get breakWaiting => 'En attente que vous ayez fini';

  @override
  String get trayBreakWaiting => 'pause en attente que vous ayez fini';

  @override
  String get settingsStartWithWindows => 'Démarrer avec Windows';

  @override
  String get settingsStartWithWindowsSubtitle =>
      'Démarre masqué dans la zone de notification';

  @override
  String get trayOpen => 'Ouvrir';

  @override
  String get trayPause30min => 'Suspendre 30 minutes';

  @override
  String get trayPause1h => 'Suspendre 1 heure';

  @override
  String get trayQuit => 'Quitter';

  @override
  String trayNextActiveIn(int minutes) {
    return 'prochaine pause active dans $minutes min';
  }

  @override
  String trayNextMicroIn(int minutes) {
    return 'prochaine pause 20-20-20 dans $minutes min';
  }

  @override
  String get notificationBody => 'C’est le moment de reposer vos yeux.';

  @override
  String get settingsDarkMode => 'Mode sombre';

  @override
  String get settingsColor => 'Couleur';

  @override
  String get colorTeal => 'Bleu canard';

  @override
  String get colorBlue => 'Bleu';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorPurple => 'Violet';

  @override
  String get colorPink => 'Rose';

  @override
  String get colorRed => 'Rouge';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorYellow => 'Jaune';

  @override
  String get colorGreen => 'Vert';

  @override
  String get settingsStart => 'Début';

  @override
  String get settingsEnd => 'Fin';

  @override
  String get settingsTimerStyle => 'Style du minuteur';

  @override
  String get timerStyleClassic => 'Classique';

  @override
  String get timerStyleRetro => 'Rétro';

  @override
  String get timerStyleAnalog => 'Analogique';

  @override
  String get timerStyleMinimal => 'Minimaliste';

  @override
  String get alarmChannelName => 'Pauses';

  @override
  String get settingsExactAlarms => 'Rappels à l’heure';

  @override
  String get settingsExactAlarmsOn =>
      'Les pauses arrivent à l’heure, même si l’application est fermée';

  @override
  String get settingsExactAlarmsOff =>
      'Les pauses peuvent arriver en retard quand le téléphone économise la batterie. Touchez pour autoriser « Alarmes et rappels ».';

  @override
  String get start => 'Démarrer';

  @override
  String get stop => 'Arrêter';

  @override
  String get timerStopped => 'Compteur arrêté';

  @override
  String get timerStoppedHint =>
      'Appuyez sur Démarrer pour compter jusqu’à la prochaine pause.';

  @override
  String get breakOverTitle => 'Pause terminée';

  @override
  String get breakOverBody => 'Bien joué. Vous pouvez revenir à l’écran.';

  @override
  String get breakOverChannelName => 'Fin de la pause';

  @override
  String get countdownChannelName => 'Compte à rebours';

  @override
  String get emergencyExit => 'Sortie d’urgence';

  @override
  String get emergencyExitHold => 'Maintenez pour quitter';

  @override
  String get emergencyExitHint => 'Maintenez pendant 3 secondes';

  @override
  String breakEndsAt(String time) {
    return 'Se termine à $time';
  }

  @override
  String get ongoingChannelName => 'Pause en cours';

  @override
  String get settingsBlockApps => 'Bloquer les applications pendant la pause';

  @override
  String get settingsBlockAppsOn =>
      'Les autres applications sont masquées jusqu’à la fin de la pause. Maintenez la sortie d’urgence 3 s pour quitter.';

  @override
  String get settingsBlockAppsOff =>
      'Non autorisé : vous ne recevez que des notifications. Touchez pour autoriser l’affichage par-dessus les autres applications.';

  @override
  String get syncTitle => 'Synchroniser les appareils';

  @override
  String get syncSignedOut =>
      'Partagez le compteur, les paramètres et l’historique entre votre PC et votre téléphone. Touchez pour vous connecter avec votre e-mail.';

  @override
  String syncStatusSynced(String email) {
    return '$email · à jour';
  }

  @override
  String syncStatusSyncing(String email) {
    return '$email · synchronisation…';
  }

  @override
  String syncStatusFailed(String email) {
    return '$email · pas de connexion, nouvel essai à venir';
  }

  @override
  String get syncSignOut => 'Se déconnecter';

  @override
  String get syncSignInTitle => 'Connexion avec votre e-mail';

  @override
  String get syncSignInHint =>
      'Utilisez le même e-mail sur tous vos appareils. Nous vous envoyons un code ; pas besoin de mot de passe.';

  @override
  String get syncEmailLabel => 'E-mail';

  @override
  String get syncSendCode => 'Envoyer le code';

  @override
  String syncCodeSent(String email) {
    return 'Nous avons envoyé un code à $email. Saisissez-le ici.';
  }

  @override
  String get syncCodeLabel => 'Code';

  @override
  String get syncVerify => 'Se connecter';

  @override
  String get syncChangeEmail => 'Changer d’e-mail';

  @override
  String get syncInvalidEmail => 'Saisissez un e-mail valide.';

  @override
  String get syncSendFailed =>
      'Impossible d’envoyer le code. Vérifiez la connexion et réessayez.';

  @override
  String get syncWrongCode => 'Le code est incorrect ou a expiré.';

  @override
  String get cancel => 'Annuler';

  @override
  String get syncRateLimited =>
      'Trop de codes ont été demandés. Attendez quelques minutes et réessayez (le serveur limite les e-mails par heure).';

  @override
  String syncServerError(String message) {
    return 'Le serveur a répondu : $message';
  }

  @override
  String syncUnexpectedError(String message) {
    return 'Une erreur s’est produite : $message';
  }

  @override
  String get stateRunning => 'En marche';

  @override
  String get statePaused => 'En pause';

  @override
  String get stateStopped => 'Arrêté';

  @override
  String get todayNone => 'Pas encore de pause aujourd’hui';

  @override
  String todayLine(String items) {
    return 'Aujourd’hui : $items';
  }

  @override
  String todayCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terminées',
      one: '1 terminée',
    );
    return '$_temp0';
  }

  @override
  String todaySnoozed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reportées',
      one: '1 reportée',
    );
    return '$_temp0';
  }

  @override
  String todaySkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passées',
      one: '1 passée',
    );
    return '$_temp0';
  }

  @override
  String todayInterrupted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interrompues',
      one: '1 interrompue',
    );
    return '$_temp0';
  }

  @override
  String todayAway(int count) {
    return '$count loin de l’écran';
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
  String get colorSystem => 'Couleur du système';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsBreaks => 'Pauses';

  @override
  String settingsBreaksSummary(int every, int minutes) {
    return 'Toutes les $every min, pendant $minutes min';
  }

  @override
  String get settingsBreaksOff => 'Pause active désactivée';

  @override
  String get settingsSchedule => 'Horaire';

  @override
  String get settingsAllDay => 'Toute la journée';

  @override
  String settingsHoursRange(String start, String end) {
    return 'De $start à $end';
  }

  @override
  String get settingsDevice => 'Cet appareil';

  @override
  String get settingsDeviceSubtitle =>
      'Quand attendre et comment les pauses s’affichent';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get languageSystem => 'Selon l’appareil';

  @override
  String get timerStoppedInactive => 'Le compteur s’est arrêté pour inactivité';

  @override
  String get timerStoppedInactiveBody =>
      'Cet ordinateur n’a pas été utilisé pendant 2 heures.';

  @override
  String get blinkPrepare => 'Clignez';

  @override
  String get blinkClose => 'Fermez';

  @override
  String get blinkSqueeze => 'Serrez';

  @override
  String get blinkOpen => 'Ouvrez';

  @override
  String blinkIntro(int count) {
    return '$count clignements lents et complets.';
  }

  @override
  String get blinkHintSound => 'Suivez le son les yeux fermés.';

  @override
  String get blinkHintVibration => 'Suivez la vibration les yeux fermés.';

  @override
  String get blinkHintScreen => 'Suivez la lumière de l’écran.';

  @override
  String blinkCount(int current, int total) {
    return '$current sur $total';
  }

  @override
  String blinkTimeLeft(Object time) {
    return 'Encore $time de pause';
  }

  @override
  String get blinkSkip => 'Passer l’exercice';

  @override
  String get blinkDone => 'C’est fait. Levez-vous et marchez un peu.';

  @override
  String get settingsGuidedBlink => 'Clignements guidés';

  @override
  String get settingsGuidedBlinkSubtitle =>
      'Jusqu’à 3 fois par jour, pendant les pauses de 3 minutes ou plus. Peut soulager la sécheresse des yeux.';

  @override
  String get settingsBlinkCues => 'Son et vibration';

  @override
  String get settingsBlinkCuesSubtitle =>
      'Pour suivre l’exercice les yeux fermés';

  @override
  String get accountDelete => 'Supprimer mon compte';

  @override
  String get accountDeleteTitle => 'Supprimer votre compte ?';

  @override
  String accountDeleteBody(Object email) {
    return 'Le compte $email et ses données sur le serveur (paramètres, compteur et historique) seront supprimés. Cette action est irréversible.';
  }

  @override
  String get accountDeleteKeeps =>
      'Chaque appareil garde son propre historique, et vos appareils ne se synchronisent plus.';

  @override
  String get accountDeleteConfirm => 'Supprimer';

  @override
  String get accountDeleteFailed =>
      'Impossible de supprimer le compte. Vérifiez la connexion et réessayez.';

  @override
  String get syncCaptchaWaiting =>
      'Terminez la vérification dans le navigateur. Le code est envoyé juste après.';

  @override
  String get syncCaptchaFailed =>
      'La vérification dans le navigateur n’a pas abouti. Réessayez.';

  @override
  String get settingsPrivacy => 'Politique de confidentialité';

  @override
  String get syncPasswordLabel => 'Mot de passe';

  @override
  String syncPasswordHint(String email) {
    return 'Saisissez le mot de passe du compte de test $email.';
  }

  @override
  String get syncWrongPassword => 'Le mot de passe est incorrect.';

  @override
  String get syncPasswordWaiting =>
      'Terminez la vérification dans le navigateur. Vous serez ensuite connecté.';

  @override
  String get syncNoConnection =>
      'Impossible de joindre le serveur. Vérifiez la connexion et réessayez.';
}
