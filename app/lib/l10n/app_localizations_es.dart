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
}
