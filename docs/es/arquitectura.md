# Arquitectura

Un núcleo común en Dart puro decide cuándo avisar; cada plataforma solo muestra el aviso.

```mermaid
flowchart TB
  subgraph UI[Interfaz Flutter]
    A[Ajustes de tiempos]
    B[Pantalla de descanso]
    C[Historial del día]
  end
  subgraph CORE[Núcleo en Dart puro]
    P[Planificador: calcula el próximo aviso]
    R[Repositorio: configuración e historial]
  end
  subgraph PLAT[Adaptadores de plataforma]
    N[Alarmas locales Android]
    L[Bloqueo de apps Android: overlay en servicio en primer plano]
    T[Bandeja con temporizador Windows]
    D[(Base de datos local)]
  end
  S[[Sincronización: Supabase, contador compartido]]
  UI --> CORE --> PLAT
  PLAT -.-> S
```

## Capas

| Capa | Carpeta | Responsabilidad |
| --- | --- | --- |
| Interfaz | `app/lib/ui/` | Pantallas y estado de la vista (providers de Riverpod, ver ADR 0004) |
| Núcleo | `app/lib/core/` | Modelos (`BreakRule`, `BreakEvent`) y planificador; sin dependencias de Flutter |
| Datos | `app/lib/data/` | `BreakRepository` y base SQLite local con Drift: ajustes, estado del planificador, apariencia e historial completo (ADR 0005) |
| Plataforma | `app/lib/platform/` | Notificaciones/alarmas en Android, bandeja e inicio automático en Windows |
| Sincronización | `app/lib/sync/` | `SyncService` y el backend de Supabase: comparte ajustes, contador e historial entre dispositivos (ADR 0007) |

## Reglas del planificador

`BreakScheduler` (`app/lib/core/scheduler/`) es puro: recibe la hora actual y un `SchedulerState` y devuelve el próximo descanso.

- El horario activo es opcional y está apagado por defecto; las reglas que lo mencionan solo aplican cuando está encendido.
- Los intervalos se cuentan desde el final del último descanso (hecho, saltado o interrumpido), o desde el inicio del horario activo, lo que sea más tarde.
- Si no hay último descanso o es de antes del horario activo de hoy, el conteo empieza cuando la app está en marcha (al abrirla o al despertar el equipo) y no al inicio del horario, así no salta un descanso de inmediato. Activar un descanso también reinicia su conteo.
- Un descanso que se atrasó dentro del horario activo de hoy (por ejemplo, si la app estuvo cerrada un rato) se lanza de inmediato; uno que caería después del horario activo pasa al día siguiente.
- Una pausa activa también reinicia el conteo del 20-20-20. El micro descanso no se muestra si falta menos de 5 min para una pausa activa.
- Posponer: 5 min, máximo 2 veces seguidas. Si al posponer se sale del horario activo, el aviso espera al día siguiente.
- Iniciar y detener: un contador detenido no tiene próximo descanso. "Iniciar" cuenta un intervalo completo desde ese momento; "Detener" borra cualquier pausa o posposición. El estado se guarda, así que el contador sigue en marcha al cerrar y abrir la app hasta "Detener".
- Pausar: la cuenta regresiva se congela. Cuando termina una pausa con tiempo o se reanuda, sigue donde iba (los próximos descansos se corren lo que duró la pausa).

## Cómo se disparan los avisos

- **Android:** Dart le pasa a Kotlin el próximo descanso y Kotlin programa una alarma nativa de `AlarmManager`, así salta aunque la app esté cerrada y sobrevive a un reinicio. Alarmas exactas si el usuario concede "Alarmas y recordatorios"; si no, una alarma normal que puede llegar tarde, y Ajustes lo avisa. Con la app abierta, su propio temporizador muestra el descanso y la alarma se cancela. Detalles en el [ADR 0008](../adr/0008-android-native-break-alarms.md).
- **Windows:** la app lleva el temporizador en proceso, porque Windows no soporta notificaciones repetitivas del sistema. Un ícono en la bandeja muestra el tiempo restante y un menú (abrir, empezar descanso, pausar/reanudar, salir). Al llegar un descanso muestra una notificación de Windows y trae al frente la pantalla de descanso, que ocupa el monitor donde está la ventana (RF-15; `desktop_settings.full_screen_break`, esquema 12, no se sincroniza). La X oculta la ventana en la bandeja; "Salir" en el menú de la bandeja cierra la app. Arranca con Windows oculta en la bandeja (configurable) y solo corre una instancia. Detalles en el [ADR 0006](../adr/0006-windows-desktop-integration.md). Además, cada segundo la app lee el tiempo desde la última entrada de teclado o mouse (`GetLastInputInfo` con `dart:ffi`, `WindowsIdle`): un descanso que llega cuando el usuario lleva ausente al menos su duración no se muestra, y al volver `AwayDetector` y `BreakScheduler.restFrom` registran la ausencia como descanso (resultado `away`), lo que reinicia el contador (RF-13). Con un celular vinculado, solo cuenta un descanso que llegó durante la ausencia ([ADR 0010](../adr/0010-away-with-a-phone.md)).
- **Ocupado (RF-14):** un descanso que llega espera mientras el usuario está ocupado y 30 s más (`BusyGate`). En Windows, `WindowsBusy` consulta `SHQueryUserNotificationState` (pantalla completa, presentación) y lee del registro (`CapabilityAccessManager\ConsentStore`) si una app usa el micrófono o la cámara. Windows no documenta una forma de saber esto último, así que una actualización podría romperlo; se ignoran los usos que quedaron abiertos de antes de iniciar Windows. El modo No molestar de Windows no se puede leer con una función documentada. En Android, `Busy` (Kotlin) revisa el filtro de interrupciones y el modo de audio, sin permisos. Con la app cerrada, la alarma del descanso conserva el plan y vuelve a mirar cada 15 s con una alarma que no despierta un celular dormido; a un descanso en curso en otro dispositivo se une por el tiempo restante. Un descanso en espera que se pasa con la pantalla apagada al menos su duración (lo ven las revisiones con el celular despierto, o un hueco entre revisiones mientras dormía) queda como resultado `away` y el siguiente se programa desde ese momento. El ajuste se guarda en cada dispositivo (`desktop_settings.wait_while_busy`, esquema 10) y no se sincroniza.
- **Contador olvidado (RF-18):** `InactivityDetector` (core) sigue el último uso del PC, también si estuvo suspendido, y tras 2 h `AppShell` guarda un estado detenido con `stoppedByInactivity` (esquema 14, se sincroniza): todos los dispositivos se detienen y pueden decir por qué. Ver el [ADR 0011](../adr/0011-stop-when-inactive.md).
- **Parpadeo guiado (RF-19):** `BlinkGuide` (core) tiene el ritmo y la regla para mostrarlo; `GuidedBlink` lo dibuja en las dos pantallas de descanso. Cada dispositivo recuerda cuándo lo mostró: `desktop_settings.blinks_shown` (esquema 15) para la pantalla propia de la app, y preferencias compartidas (`BlinkCues.kt`) para la capa de Android, que funciona sin la base de datos y recibe esas horas como argumento. Los sonidos se crean en memoria y suenan con `PlaySoundW` por `dart:ffi` (`WindowsTones`); Android vibra con el permiso `VIBRATE`, que no pide confirmación. Los dos ajustes se sincronizan.

## Bloqueo de apps durante el descanso (Android)

Decisiones en [ADR 0003](../adr/0003-android-break-lock.md) y [ADR 0009](../adr/0009-android-break-overlay.md).

1. Al llegar la hora (la alarma con la app cerrada, o el temporizador de la propia app), Kotlin (`BreakSession`) muestra una ventana `TYPE_APPLICATION_OVERLAY` a pantalla completa (permiso `SYSTEM_ALERT_WINDOW`, "Mostrar sobre otras apps") y después inicia un **servicio en primer plano** con una notificación fija. Queda encima de cualquier app, también si el usuario pulsa Inicio o Recientes.
2. La capa la dibuja un segundo motor de Flutter (`overlayMain`) con el estilo de temporizador elegido y una sugerencia. Mientras suena el teléfono o hay una llamada, se aparta.
3. Al terminar el descanso (alarma exacta), o con la salida de emergencia (mantener 3 s, "interrumpido"), Kotlin quita la capa, avisa "Descanso terminado" (también en la pantalla de bloqueo), programa el siguiente descanso según el plan que mandó Dart y guarda el resultado. La app lo registra cuando se ejecuta.
4. Sin el permiso, la alarma muestra una notificación y la app enseña su propia pantalla de descanso. Ajustes muestra el estado y abre la pantalla del permiso.

**Límites:** el usuario puede revocar el permiso en Ajustes, bajar el panel de notificaciones o apagar la pantalla; algunas marcas cierran servicios en segundo plano. Es un compromiso personal, no un bloqueo inviolable. Se consideró un `AccessibilityService` que reabriera la capa y se descartó ([ADR 0003](../adr/0003-android-break-lock.md)).

## Sincronización

Decisión en el [ADR 0007](../adr/0007-shared-countdown-with-supabase.md); configuración en [configurar-sincronizacion.md](configurar-sincronizacion.md). El PC y el celular comparten un solo contador mediante Supabase. Como el próximo descanso se calcula a partir del estado del planificador y de los ajustes, basta con compartir eso para que todos los dispositivos calculen la misma hora, así que el descanso salta en todos a la vez.

- **Servidor** (`supabase/migrations/`): `sync_settings` y `sync_scheduler_state` (una fila JSON por cuenta, con la hora del cambio en el dispositivo) y `break_events`. La seguridad por fila limita cada cuenta a sus filas. `push_settings` / `push_scheduler_state` guardan una subida solo si no es más antigua que la guardada.
- **Dispositivo:** cada fila en Drift lleva `changed_at_ms` y `pending_sync`; los eventos llevan un `sync_id` compartido (esquema 8). `BreakRepository.onLocalChange` avisa a `SyncService` de los cambios locales; este sube lo pendiente (o baja lo del servidor si es más nuevo), sube los eventos nuevos y baja los de los demás desde un cursor. Corre tras cada cambio (espera de 100 ms), cada 5 minutos y al volver a la app. Los ajustes y el contador, y el historial, se sincronizan por carriles separados, para que una bajada lenta del historial nunca frene un cambio. Una fila de ajustes o del contador que llega en tiempo real se guarda al instante, solo si es más nueva que la guardada (la comprobación y la escritura van en una sola transacción); una entrada nueva del historial se baja poco después.
- **Descanso en curso:** `SchedulerState.ongoingBreak` (esquema 9) se marca cuando un descanso empieza en cualquier dispositivo (`BreakScheduler.beginBreak`) y se borra con su resultado, al iniciar, detener, pausar o reanudar. Los demás dispositivos lo muestran por el tiempo restante; cuando se borra en otro, cierran su pantalla de descanso o la capa de Android (`endBreak`) sin registrar nada.
- **App:** tras una bajada, el shell recarga `BreakController`. En Android en segundo plano se reprograma la alarma. La conexión en tiempo real sigue abierta en segundo plano (`RealtimeLifecycleOptions.manual`).
- **Push:** tras subir un cambio, el dispositivo que lo hizo llama a la función `notify-devices` con los descansos que calculó (`pushPayload`: el descanso en curso y el próximo, cada uno con su siguiente). La función envía un mensaje de datos FCM de alta prioridad a los otros dispositivos de la cuenta (`push_tokens`). En Android, `PushService` / `BreakPush` (Kotlin) lo aplican con la app cerrada: muestran el descanso en curso (capa) por el tiempo restante, terminan uno que acabó en otro dispositivo o programan la siguiente alarma, con los textos y el aspecto del último plan que dio la app. La función añade el id de la cuenta que envía, tomado de su sesión verificada, y `BreakPush` solo sigue los push de la cuenta con la sesión iniciada en el dispositivo (Dart se lo indica al iniciar y cerrar sesión; al cerrar sesión también se borra la fila del dispositivo en `push_tokens`). La app abierta ignora los push y sigue el tiempo real. El token de FCM se lee en nativo, así que Dart no depende de Firebase y Windows no se ve afectado. El celular se registra en Firebase solo con la sesión iniciada.
