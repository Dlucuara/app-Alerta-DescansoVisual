// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Off Screen';

  @override
  String get navHome => 'Inicio';

  @override
  String get navHistory => 'Historial';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get nextActiveBreak => 'Próxima pausa activa';

  @override
  String get nextMicroBreak => 'Próximo descanso 20-20-20';

  @override
  String atTime(String time) {
    return 'a las $time';
  }

  @override
  String tomorrowAtTime(String time) {
    return 'mañana a las $time';
  }

  @override
  String onDateAtTime(String date, String time) {
    return 'el $date a las $time';
  }

  @override
  String get noBreaksScheduled => 'No hay descansos programados';

  @override
  String pausedUntil(String time) {
    return 'Pausado hasta las $time';
  }

  @override
  String get startNow => 'Empezar descanso ahora';

  @override
  String get pause => 'Pausar';

  @override
  String get pause30min => '30 minutos';

  @override
  String get pause1h => '1 hora';

  @override
  String get resume => 'Reanudar';

  @override
  String get todaySummary => 'Hoy';

  @override
  String get breakActiveTitle => 'Pausa activa';

  @override
  String get breakMicroTitle => 'Descanso 20-20-20';

  @override
  String snooze(int minutes) {
    return 'Posponer $minutes min';
  }

  @override
  String get skip => 'Saltar';

  @override
  String get tipLookFar => 'Mira algo que esté a unos 6 metros.';

  @override
  String get tipBlink => 'Parpadea despacio diez veces.';

  @override
  String get tipCloseEyes => 'Cierra los ojos y relaja la cara.';

  @override
  String get tipStretch => 'Ponte de pie y estira los brazos y la espalda.';

  @override
  String get tipWalk => 'Camina un poco.';

  @override
  String get tipNeck => 'Gira los hombros y mueve el cuello con suavidad.';

  @override
  String get tipWater => 'Toma un poco de agua.';

  @override
  String get historyEmpty => 'No hay descansos registrados este día.';

  @override
  String get historyDay => 'Día';

  @override
  String get historyWeek => 'Semana';

  @override
  String get previousWeek => 'Semana anterior';

  @override
  String get nextWeek => 'Semana siguiente';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String get weekEmpty => 'No hay pausas activas registradas esta semana.';

  @override
  String weekPercent(int percent) {
    return '$percent %';
  }

  @override
  String weekRested(int rested, int total) {
    return '$rested de $total descansos';
  }

  @override
  String weekVsPrevious(String change) {
    return 'Frente a la semana anterior: $change';
  }

  @override
  String weekVsSameDays(String change) {
    return 'Frente a los mismos días de la semana pasada: $change';
  }

  @override
  String weekMore(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points puntos más',
      one: '1 punto más',
    );
    return '$_temp0';
  }

  @override
  String weekLess(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points puntos menos',
      one: '1 punto menos',
    );
    return '$_temp0';
  }

  @override
  String get weekSame => 'igual';

  @override
  String get weekKeyRested => 'Descansaste';

  @override
  String get weekKeyLost => 'Perdido';

  @override
  String weekDayCount(int rested, int total) {
    return '$rested de $total';
  }

  @override
  String get weekDayNone => 'sin pausas activas';

  @override
  String get weekNoneLost => 'No perdiste ninguno.';

  @override
  String weekLostAt(String outcome, String time) {
    return '$outcome a las $time';
  }

  @override
  String weekSnoozes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pospusiste un descanso $count veces.',
      one: 'Pospusiste un descanso 1 vez.',
    );
    return '$_temp0';
  }

  @override
  String weekLostHours(String from, String to) {
    return 'La mayoría de los que perdiste fueron entre las $from y las $to.';
  }

  @override
  String weekMicro(int rested, int total) {
    return 'Descansos 20-20-20: $rested de $total.';
  }

  @override
  String get previousDay => 'Día anterior';

  @override
  String get nextDay => 'Día siguiente';

  @override
  String get outcomeCompleted => 'Hecho';

  @override
  String get outcomeSnoozed => 'Pospuesto';

  @override
  String get outcomeSkipped => 'Saltado';

  @override
  String get outcomeInterrupted => 'Interrumpido';

  @override
  String get outcomeAway => 'Ausente';

  @override
  String get settingsActiveBreak => 'Pausa activa';

  @override
  String settingsEvery(int minutes) {
    return 'Cada $minutes min';
  }

  @override
  String settingsFor(int minutes) {
    return 'Durante $minutes min';
  }

  @override
  String get settingsMicroBreak => 'Micro descanso 20-20-20';

  @override
  String get settingsMicroSubtitle => 'Cada 20 min, mira a 6 m durante 20 s';

  @override
  String get settingsLimitHours => 'Limitar a un horario';

  @override
  String get settingsLimitHoursSubtitle => 'Solo avisar entre estas horas';

  @override
  String get settingsWaitBusy => 'No interrumpir si estoy ocupado';

  @override
  String get settingsWaitBusyWindows =>
      'App a pantalla completa, o micrófono o cámara en uso: el descanso espera a que termines';

  @override
  String get settingsWaitBusyAndroid =>
      'No molestar o una llamada: el descanso espera a que termines';

  @override
  String get settingsFullScreen => 'Descanso a pantalla completa';

  @override
  String get settingsFullScreenSubtitle =>
      'El descanso ocupa el monitor donde está la app';

  @override
  String get breakWaiting => 'En espera hasta que termines';

  @override
  String get trayBreakWaiting => 'descanso en espera hasta que termines';

  @override
  String get settingsStartWithWindows => 'Iniciar con Windows';

  @override
  String get settingsStartWithWindowsSubtitle => 'Arranca oculta en la bandeja';

  @override
  String get trayOpen => 'Abrir';

  @override
  String get trayPause30min => 'Pausar 30 minutos';

  @override
  String get trayPause1h => 'Pausar 1 hora';

  @override
  String get trayQuit => 'Salir';

  @override
  String trayNextActiveIn(int minutes) {
    return 'próxima pausa activa en $minutes min';
  }

  @override
  String trayNextMicroIn(int minutes) {
    return 'próximo descanso 20-20-20 en $minutes min';
  }

  @override
  String get notificationBody => 'Es hora de descansar la vista.';

  @override
  String get settingsDarkMode => 'Modo oscuro';

  @override
  String get settingsColor => 'Color';

  @override
  String get colorTeal => 'Verde azulado';

  @override
  String get colorBlue => 'Azul';

  @override
  String get colorIndigo => 'Índigo';

  @override
  String get colorPurple => 'Morado';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorRed => 'Rojo';

  @override
  String get colorOrange => 'Naranja';

  @override
  String get colorYellow => 'Amarillo';

  @override
  String get colorGreen => 'Verde';

  @override
  String get settingsStart => 'Inicio';

  @override
  String get settingsEnd => 'Fin';

  @override
  String get settingsTimerStyle => 'Estilo del temporizador';

  @override
  String get timerStyleClassic => 'Clásico';

  @override
  String get timerStyleRetro => 'Retro';

  @override
  String get timerStyleAnalog => 'Analógico';

  @override
  String get timerStyleMinimal => 'Minimalista';

  @override
  String get alarmChannelName => 'Descansos';

  @override
  String get settingsExactAlarms => 'Avisos puntuales';

  @override
  String get settingsExactAlarmsOn =>
      'Los descansos llegan a su hora, aunque la app esté cerrada';

  @override
  String get settingsExactAlarmsOff =>
      'Los descansos pueden llegar tarde mientras el celular ahorra batería. Toca para permitir \"Alarmas y recordatorios\".';

  @override
  String get start => 'Iniciar';

  @override
  String get stop => 'Detener';

  @override
  String get timerStopped => 'Contador detenido';

  @override
  String get timerStoppedHint =>
      'Pulsa Iniciar para empezar a contar hasta el próximo descanso.';

  @override
  String get breakOverTitle => 'Descanso terminado';

  @override
  String get breakOverBody => 'Bien hecho. Ya puedes volver a la pantalla.';

  @override
  String get breakOverChannelName => 'Fin del descanso';

  @override
  String get countdownChannelName => 'Cuenta atrás';

  @override
  String get emergencyExit => 'Salida de emergencia';

  @override
  String get emergencyExitHold => 'Mantén pulsado para salir';

  @override
  String get emergencyExitHint => 'Mantén pulsado 3 segundos';

  @override
  String breakEndsAt(String time) {
    return 'Termina a las $time';
  }

  @override
  String get ongoingChannelName => 'Descanso en curso';

  @override
  String get settingsBlockApps => 'Bloquear apps durante el descanso';

  @override
  String get settingsBlockAppsOn =>
      'Las demás apps quedan tapadas hasta que termine el descanso. Mantén pulsada la salida de emergencia 3 s para salir.';

  @override
  String get settingsBlockAppsOff =>
      'Sin permiso: solo recibes avisos. Toca para permitir \"Mostrar sobre otras apps\".';

  @override
  String get syncTitle => 'Sincronizar dispositivos';

  @override
  String get syncSignedOut =>
      'Comparte el contador, los ajustes y el historial entre tu PC y tu celular. Toca para entrar con tu correo.';

  @override
  String syncStatusSynced(String email) {
    return '$email · al día';
  }

  @override
  String syncStatusSyncing(String email) {
    return '$email · sincronizando…';
  }

  @override
  String syncStatusFailed(String email) {
    return '$email · sin conexión, se reintentará';
  }

  @override
  String get syncSignOut => 'Cerrar sesión';

  @override
  String get syncSignInTitle => 'Entrar con tu correo';

  @override
  String get syncSignInHint =>
      'Usa el mismo correo en todos tus dispositivos. Te enviamos un código; no hace falta contraseña.';

  @override
  String get syncEmailLabel => 'Correo';

  @override
  String get syncSendCode => 'Enviar código';

  @override
  String syncCodeSent(String email) {
    return 'Te enviamos un código a $email. Escríbelo aquí.';
  }

  @override
  String get syncCodeLabel => 'Código';

  @override
  String get syncVerify => 'Entrar';

  @override
  String get syncChangeEmail => 'Cambiar correo';

  @override
  String get syncInvalidEmail => 'Escribe un correo válido.';

  @override
  String get syncSendFailed =>
      'No se pudo enviar el código. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get syncWrongCode => 'El código no es válido o ya caducó.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get syncRateLimited =>
      'Se pidieron demasiados códigos. Espera unos minutos e inténtalo de nuevo (el servidor limita los correos por hora).';

  @override
  String syncServerError(String message) {
    return 'El servidor respondió: $message';
  }

  @override
  String syncUnexpectedError(String message) {
    return 'Algo falló: $message';
  }

  @override
  String get stateRunning => 'En marcha';

  @override
  String get statePaused => 'En pausa';

  @override
  String get stateStopped => 'Detenido';

  @override
  String get todayNone => 'Hoy aún no hay descansos';

  @override
  String todayLine(String items) {
    return 'Hoy: $items';
  }

  @override
  String todayCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hechos',
      one: '1 hecho',
    );
    return '$_temp0';
  }

  @override
  String todaySnoozed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pospuestos',
      one: '1 pospuesto',
    );
    return '$_temp0';
  }

  @override
  String todaySkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saltados',
      one: '1 saltado',
    );
    return '$_temp0';
  }

  @override
  String todayInterrupted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interrumpidos',
      one: '1 interrumpido',
    );
    return '$_temp0';
  }

  @override
  String todayAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lejos de la pantalla',
      one: '1 lejos de la pantalla',
    );
    return '$_temp0';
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
  String get colorSystem => 'Del sistema';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsBreaks => 'Descansos';

  @override
  String settingsBreaksSummary(int every, int minutes) {
    return 'Cada $every min, durante $minutes min';
  }

  @override
  String get settingsBreaksOff => 'Pausa activa desactivada';

  @override
  String get settingsSchedule => 'Horario';

  @override
  String get settingsAllDay => 'Todo el día';

  @override
  String settingsHoursRange(String start, String end) {
    return 'De $start a $end';
  }

  @override
  String get settingsDevice => 'Este dispositivo';

  @override
  String get settingsDeviceSubtitle =>
      'Cuándo esperar y cómo se muestran los descansos';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Según el dispositivo';

  @override
  String get timerStoppedInactive => 'El contador se detuvo por inactividad';

  @override
  String get timerStoppedInactiveBody =>
      'No se usó este computador durante 2 horas.';

  @override
  String get blinkPrepare => 'Parpadea';

  @override
  String get blinkClose => 'Cierra';

  @override
  String get blinkSqueeze => 'Aprieta';

  @override
  String get blinkOpen => 'Abre';

  @override
  String blinkIntro(int count) {
    return '$count parpadeos lentos y completos.';
  }

  @override
  String get blinkHintSound => 'Sigue el sonido con los ojos cerrados.';

  @override
  String get blinkHintVibration => 'Sigue la vibración con los ojos cerrados.';

  @override
  String get blinkHintScreen => 'Sigue la luz de la pantalla.';

  @override
  String blinkCount(int current, int total) {
    return '$current de $total';
  }

  @override
  String blinkTimeLeft(Object time) {
    return 'Quedan $time de descanso';
  }

  @override
  String get blinkSkip => 'Omitir parpadeo';

  @override
  String get blinkDone => 'Listo. Ahora levántate y camina un poco.';

  @override
  String get settingsGuidedBlink => 'Parpadeo guiado';

  @override
  String get settingsGuidedBlinkSubtitle =>
      'Hasta 3 veces al día, en pausas de 3 minutos o más. Puede aliviar la sequedad de los ojos.';

  @override
  String get settingsBlinkCues => 'Sonido y vibración';

  @override
  String get settingsBlinkCuesSubtitle =>
      'Para seguir el parpadeo con los ojos cerrados';

  @override
  String get accountDelete => 'Borrar mi cuenta';

  @override
  String get accountDeleteTitle => '¿Borrar tu cuenta?';

  @override
  String accountDeleteBody(Object email) {
    return 'Se borrarán la cuenta $email y sus datos en el servidor (ajustes, contador e historial). No se puede deshacer.';
  }

  @override
  String get accountDeleteKeeps =>
      'Cada dispositivo conserva su propio historial, y tus dispositivos dejan de sincronizarse.';

  @override
  String get accountDeleteConfirm => 'Borrar';

  @override
  String get accountDeleteFailed =>
      'No se pudo borrar la cuenta. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get syncCaptchaWaiting =>
      'Completa la comprobación en el navegador. Después se envía el código.';

  @override
  String get syncCaptchaFailed =>
      'No se pudo completar la comprobación en el navegador. Inténtalo de nuevo.';

  @override
  String get settingsPrivacy => 'Política de privacidad';

  @override
  String get syncPasswordLabel => 'Contraseña';

  @override
  String syncPasswordHint(String email) {
    return 'Escribe la contraseña de la cuenta de prueba $email.';
  }

  @override
  String get syncWrongPassword => 'La contraseña no es correcta.';

  @override
  String get syncPasswordWaiting =>
      'Completa la comprobación en el navegador. Después entras en la cuenta.';

  @override
  String get syncNoConnection =>
      'No se pudo conectar con el servidor. Revisa la conexión e inténtalo de nuevo.';
}
