// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Off Screen';

  @override
  String get navHome => 'Início';

  @override
  String get navHistory => 'Histórico';

  @override
  String get navSettings => 'Configurações';

  @override
  String get nextActiveBreak => 'Próxima pausa ativa';

  @override
  String get nextMicroBreak => 'Próxima pausa 20-20-20';

  @override
  String atTime(String time) {
    return 'às $time';
  }

  @override
  String tomorrowAtTime(String time) {
    return 'amanhã às $time';
  }

  @override
  String onDateAtTime(String date, String time) {
    return '$date às $time';
  }

  @override
  String get noBreaksScheduled => 'Nenhuma pausa programada';

  @override
  String pausedUntil(String time) {
    return 'Pausado até $time';
  }

  @override
  String get startNow => 'Começar pausa agora';

  @override
  String get pause => 'Pausar';

  @override
  String get pause30min => '30 minutos';

  @override
  String get pause1h => '1 hora';

  @override
  String get resume => 'Retomar';

  @override
  String get todaySummary => 'Hoje';

  @override
  String get breakActiveTitle => 'Pausa ativa';

  @override
  String get breakMicroTitle => 'Pausa 20-20-20';

  @override
  String snooze(int minutes) {
    return 'Adiar $minutes min';
  }

  @override
  String get skip => 'Pular';

  @override
  String get tipLookFar => 'Olhe para algo a cerca de 6 metros.';

  @override
  String get tipBlink => 'Pisque devagar dez vezes.';

  @override
  String get tipCloseEyes => 'Feche os olhos e relaxe o rosto.';

  @override
  String get tipStretch => 'Levante-se e alongue os braços e as costas.';

  @override
  String get tipWalk => 'Caminhe um pouco.';

  @override
  String get tipNeck => 'Gire os ombros e mova o pescoço com suavidade.';

  @override
  String get tipWater => 'Beba um pouco de água.';

  @override
  String get historyEmpty => 'Nenhuma pausa registrada neste dia.';

  @override
  String get historyDay => 'Dia';

  @override
  String get historyWeek => 'Semana';

  @override
  String get previousWeek => 'Semana anterior';

  @override
  String get nextWeek => 'Próxima semana';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String get weekEmpty => 'Nenhuma pausa ativa registrada nesta semana.';

  @override
  String weekPercent(int percent) {
    return '$percent%';
  }

  @override
  String weekRested(int rested, int total) {
    return '$rested de $total pausas';
  }

  @override
  String weekVsPrevious(String change) {
    return 'Em relação à semana anterior: $change';
  }

  @override
  String weekVsSameDays(String change) {
    return 'Em relação aos mesmos dias da semana passada: $change';
  }

  @override
  String weekMore(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pontos a mais',
      one: '1 ponto a mais',
    );
    return '$_temp0';
  }

  @override
  String weekLess(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pontos a menos',
      one: '1 ponto a menos',
    );
    return '$_temp0';
  }

  @override
  String get weekSame => 'igual';

  @override
  String get weekKeyRested => 'Você descansou';

  @override
  String get weekKeyLost => 'Perdida';

  @override
  String weekDayCount(int rested, int total) {
    return '$rested de $total';
  }

  @override
  String get weekDayNone => 'sem pausas ativas';

  @override
  String get weekNoneLost => 'Você não perdeu nenhuma.';

  @override
  String weekLostAt(String outcome, String time) {
    return '$outcome às $time';
  }

  @override
  String weekSnoozes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você adiou uma pausa $count vezes.',
      one: 'Você adiou uma pausa 1 vez.',
    );
    return '$_temp0';
  }

  @override
  String weekLostHours(String from, String to) {
    return 'A maioria das que você perdeu foi entre $from e $to.';
  }

  @override
  String weekMicro(int rested, int total) {
    return 'Pausas 20-20-20: $rested de $total.';
  }

  @override
  String get previousDay => 'Dia anterior';

  @override
  String get nextDay => 'Próximo dia';

  @override
  String get outcomeCompleted => 'Feita';

  @override
  String get outcomeSnoozed => 'Adiada';

  @override
  String get outcomeSkipped => 'Pulada';

  @override
  String get outcomeInterrupted => 'Interrompida';

  @override
  String get outcomeAway => 'Ausente';

  @override
  String get settingsActiveBreak => 'Pausa ativa';

  @override
  String settingsEvery(int minutes) {
    return 'A cada $minutes min';
  }

  @override
  String settingsFor(int minutes) {
    return 'Durante $minutes min';
  }

  @override
  String get settingsMicroBreak => 'Micropausa 20-20-20';

  @override
  String get settingsMicroSubtitle => 'A cada 20 min, olhe a 6 m por 20 s';

  @override
  String get settingsLimitHours => 'Limitar a um horário';

  @override
  String get settingsLimitHoursSubtitle => 'Avisar só entre estes horários';

  @override
  String get settingsWaitBusy => 'Não interromper quando estou ocupado';

  @override
  String get settingsWaitBusyWindows =>
      'App em tela cheia, ou microfone ou câmera em uso: a pausa espera você terminar';

  @override
  String get settingsWaitBusyAndroid =>
      'Não perturbe ou uma chamada: a pausa espera você terminar';

  @override
  String get settingsFullScreen => 'Pausa em tela cheia';

  @override
  String get settingsFullScreenSubtitle =>
      'A pausa ocupa o monitor onde está o app';

  @override
  String get breakWaiting => 'Esperando você terminar';

  @override
  String get trayBreakWaiting => 'pausa esperando você terminar';

  @override
  String get settingsStartWithWindows => 'Iniciar com o Windows';

  @override
  String get settingsStartWithWindowsSubtitle => 'Inicia oculto na bandeja';

  @override
  String get trayOpen => 'Abrir';

  @override
  String get trayPause30min => 'Pausar 30 minutos';

  @override
  String get trayPause1h => 'Pausar 1 hora';

  @override
  String get trayQuit => 'Sair';

  @override
  String trayNextActiveIn(int minutes) {
    return 'próxima pausa ativa em $minutes min';
  }

  @override
  String trayNextMicroIn(int minutes) {
    return 'próxima pausa 20-20-20 em $minutes min';
  }

  @override
  String get notificationBody => 'Hora de descansar os olhos.';

  @override
  String get settingsDarkMode => 'Modo escuro';

  @override
  String get settingsColor => 'Cor';

  @override
  String get colorTeal => 'Verde-azulado';

  @override
  String get colorBlue => 'Azul';

  @override
  String get colorIndigo => 'Índigo';

  @override
  String get colorPurple => 'Roxo';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorRed => 'Vermelho';

  @override
  String get colorOrange => 'Laranja';

  @override
  String get colorYellow => 'Amarelo';

  @override
  String get colorGreen => 'Verde';

  @override
  String get settingsStart => 'Início';

  @override
  String get settingsEnd => 'Fim';

  @override
  String get settingsTimerStyle => 'Estilo do temporizador';

  @override
  String get timerStyleClassic => 'Clássico';

  @override
  String get timerStyleRetro => 'Retrô';

  @override
  String get timerStyleAnalog => 'Analógico';

  @override
  String get timerStyleMinimal => 'Minimalista';

  @override
  String get alarmChannelName => 'Pausas';

  @override
  String get settingsExactAlarms => 'Avisos pontuais';

  @override
  String get settingsExactAlarmsOn =>
      'As pausas chegam na hora, mesmo com o app fechado';

  @override
  String get settingsExactAlarmsOff =>
      'As pausas podem atrasar enquanto o celular economiza bateria. Toque para permitir \"Alarmes e lembretes\".';

  @override
  String get start => 'Iniciar';

  @override
  String get stop => 'Parar';

  @override
  String get timerStopped => 'Contador parado';

  @override
  String get timerStoppedHint =>
      'Toque em Iniciar para contar até a próxima pausa.';

  @override
  String get breakOverTitle => 'Pausa terminada';

  @override
  String get breakOverBody => 'Muito bem. Você já pode voltar à tela.';

  @override
  String get breakOverChannelName => 'Fim da pausa';

  @override
  String get countdownChannelName => 'Contagem regressiva';

  @override
  String get emergencyExit => 'Saída de emergência';

  @override
  String get emergencyExitHold => 'Segure para sair';

  @override
  String get emergencyExitHint => 'Segure por 3 segundos';

  @override
  String breakEndsAt(String time) {
    return 'Termina às $time';
  }

  @override
  String get ongoingChannelName => 'Pausa em andamento';

  @override
  String get settingsBlockApps => 'Bloquear apps durante a pausa';

  @override
  String get settingsBlockAppsOn =>
      'Os outros apps ficam cobertos até a pausa terminar. Segure a saída de emergência por 3 s para sair.';

  @override
  String get settingsBlockAppsOff =>
      'Sem permissão: você só recebe avisos. Toque para permitir \"Sobrepor a outros apps\".';

  @override
  String get syncTitle => 'Sincronizar dispositivos';

  @override
  String get syncSignedOut =>
      'Compartilhe o contador, as configurações e o histórico entre seu PC e seu celular. Toque para entrar com seu e-mail.';

  @override
  String syncStatusSynced(String email) {
    return '$email · em dia';
  }

  @override
  String syncStatusSyncing(String email) {
    return '$email · sincronizando…';
  }

  @override
  String syncStatusFailed(String email) {
    return '$email · sem conexão, vamos tentar de novo';
  }

  @override
  String get syncSignOut => 'Sair da conta';

  @override
  String get syncSignInTitle => 'Entrar com seu e-mail';

  @override
  String get syncSignInHint =>
      'Use o mesmo e-mail em todos os dispositivos. Enviamos um código; não precisa de senha.';

  @override
  String get syncEmailLabel => 'E-mail';

  @override
  String get syncSendCode => 'Enviar código';

  @override
  String syncCodeSent(String email) {
    return 'Enviamos um código para $email. Digite-o aqui.';
  }

  @override
  String get syncCodeLabel => 'Código';

  @override
  String get syncVerify => 'Entrar';

  @override
  String get syncChangeEmail => 'Mudar e-mail';

  @override
  String get syncInvalidEmail => 'Digite um e-mail válido.';

  @override
  String get syncSendFailed =>
      'Não foi possível enviar o código. Verifique a conexão e tente de novo.';

  @override
  String get syncWrongCode => 'O código está errado ou expirou.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get syncRateLimited =>
      'Foram pedidos códigos demais. Espere alguns minutos e tente de novo (o servidor limita os e-mails por hora).';

  @override
  String syncServerError(String message) {
    return 'O servidor respondeu: $message';
  }

  @override
  String syncUnexpectedError(String message) {
    return 'Algo deu errado: $message';
  }

  @override
  String get stateRunning => 'Ativo';

  @override
  String get statePaused => 'Em pausa';

  @override
  String get stateStopped => 'Parado';

  @override
  String get todayNone => 'Nenhuma pausa hoje ainda';

  @override
  String todayLine(String items) {
    return 'Hoje: $items';
  }

  @override
  String todayCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count feitas',
      one: '1 feita',
    );
    return '$_temp0';
  }

  @override
  String todaySnoozed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adiadas',
      one: '1 adiada',
    );
    return '$_temp0';
  }

  @override
  String todaySkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puladas',
      one: '1 pulada',
    );
    return '$_temp0';
  }

  @override
  String todayInterrupted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interrompidas',
      one: '1 interrompida',
    );
    return '$_temp0';
  }

  @override
  String todayAway(int count) {
    return '$count longe da tela';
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
  String get colorSystem => 'Do sistema';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get settingsBreaks => 'Pausas';

  @override
  String settingsBreaksSummary(int every, int minutes) {
    return 'A cada $every min, durante $minutes min';
  }

  @override
  String get settingsBreaksOff => 'Pausa ativa desativada';

  @override
  String get settingsSchedule => 'Horário';

  @override
  String get settingsAllDay => 'O dia todo';

  @override
  String settingsHoursRange(String start, String end) {
    return 'Das $start às $end';
  }

  @override
  String get settingsDevice => 'Este dispositivo';

  @override
  String get settingsDeviceSubtitle =>
      'Quando esperar e como as pausas aparecem';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Conforme o dispositivo';

  @override
  String get timerStoppedInactive => 'O contador parou por inatividade';

  @override
  String get timerStoppedInactiveBody =>
      'Este computador não foi usado por 2 horas.';

  @override
  String get blinkPrepare => 'Pisque';

  @override
  String get blinkClose => 'Feche';

  @override
  String get blinkSqueeze => 'Aperte';

  @override
  String get blinkOpen => 'Abra';

  @override
  String blinkIntro(int count) {
    return '$count piscadas lentas e completas.';
  }

  @override
  String get blinkHintSound => 'Siga o som com os olhos fechados.';

  @override
  String get blinkHintVibration => 'Siga a vibração com os olhos fechados.';

  @override
  String get blinkHintScreen => 'Siga a luz da tela.';

  @override
  String blinkCount(int current, int total) {
    return '$current de $total';
  }

  @override
  String blinkTimeLeft(Object time) {
    return 'Faltam $time de pausa';
  }

  @override
  String get blinkSkip => 'Pular o exercício';

  @override
  String get blinkDone => 'Pronto. Agora levante-se e caminhe um pouco.';

  @override
  String get settingsGuidedBlink => 'Piscadas guiadas';

  @override
  String get settingsGuidedBlinkSubtitle =>
      'Até 3 vezes por dia, em pausas de 3 minutos ou mais. Pode aliviar o ressecamento dos olhos.';

  @override
  String get settingsBlinkCues => 'Som e vibração';

  @override
  String get settingsBlinkCuesSubtitle =>
      'Para seguir as piscadas com os olhos fechados';

  @override
  String get accountDelete => 'Excluir minha conta';

  @override
  String get accountDeleteTitle => 'Excluir sua conta?';

  @override
  String accountDeleteBody(Object email) {
    return 'A conta $email e seus dados no servidor (configurações, contador e histórico) serão excluídos. Não é possível desfazer.';
  }

  @override
  String get accountDeleteKeeps =>
      'Cada dispositivo mantém seu próprio histórico, e seus dispositivos deixam de sincronizar.';

  @override
  String get accountDeleteConfirm => 'Excluir';

  @override
  String get accountDeleteFailed =>
      'Não foi possível excluir a conta. Verifique a conexão e tente de novo.';

  @override
  String get syncCaptchaWaiting =>
      'Conclua a verificação no navegador. Depois o código é enviado.';

  @override
  String get syncCaptchaFailed =>
      'Não foi possível concluir a verificação no navegador. Tente de novo.';

  @override
  String get settingsPrivacy => 'Política de privacidade';

  @override
  String get syncPasswordLabel => 'Senha';

  @override
  String syncPasswordHint(String email) {
    return 'Digite a senha da conta de teste $email.';
  }

  @override
  String get syncWrongPassword => 'A senha não está correta.';

  @override
  String get syncPasswordWaiting =>
      'Conclua a verificação no navegador. Depois você entra na conta.';

  @override
  String get syncNoConnection =>
      'Não foi possível conectar ao servidor. Verifique a conexão e tente de novo.';
}
