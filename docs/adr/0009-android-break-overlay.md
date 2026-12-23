# ADR 0009: How the Android break overlay is built

- Status: Accepted
- Date: 2026-12-10

## Context

[ADR 0003](0003-android-break-lock.md) decided to cover other apps during a break with a full-screen overlay drawn from a foreground service. This ADR records how it is built. The break must also run, end and be recorded with the app closed, and the next break must be scheduled without the app ([ADR 0008](0008-android-native-break-alarms.md)).

## Decisions

- **Drawn with Flutter.** The overlay is a second Flutter engine started with its own Dart entry point (`overlayMain` in `main.dart`) and shown in a `FlutterView` added to `WindowManager` as a `TYPE_APPLICATION_OVERLAY` window. It reuses the timer styles, theme, tips and translations of the app. Kotlin (`BreakSession`) owns the break; Dart only draws it.
- **Always the overlay on Android**, also when the break starts with the app open. The app's own break screen remains for Windows and as the fallback when "Display over other apps" is not allowed (then the alarm posts a notification, as before).
- **Only an emergency exit.** No snooze or skip in the overlay: holding a button for 3 s ends the break as "interrupted" (FR-11). Back does nothing. Confirmed by the owner on 2026-12-22: being able to postpone on the phone would defeat the break. The button is one slim, always visible line, so the sunrise keeps the screen.
- **Calls without an extra permission.** While the phone rings or a call is on (`AudioManager` mode `RINGTONE`, `IN_CALL` or `IN_COMMUNICATION`, checked every second) the overlay steps aside and comes back after. `READ_PHONE_STATE` is not needed.
- **Order on start:** save the break, show the overlay, then start the foreground service (`specialUse`), because Android 15+ only lets a background app start one while its overlay is visible. The service shows an ongoing notification with the time left (public on the lock screen).
- **Ending:** an exact alarm at the end of the break (and, as a backup, the overlay itself when its countdown reaches zero) finishes it: the overlay is removed, the result is queued, "Break over" is notified (public on the lock screen) and the follow-up break is scheduled.
- **Break plan.** Dart sends Kotlin a plan with each alarm: kind, duration, timer style, accent, localized texts and the **follow-up** (the delay, kind and duration of the break after this one, computed by the scheduler assuming the break is completed). When every break is alike (no 20-20-20, no active hours, no pause) the follow-up repeats, so breaks keep coming with the app closed; otherwise only the next one is scheduled until the app runs again.
- **Results back to the app.** Ended breaks are kept in shared preferences. The app takes them at start, when it comes to the foreground and when Kotlin tells it (`resultsReady`), and records each one in the history and the scheduler with its real time. The app's schedule then replaces the follow-up.
- The break, the results and the next alarm are written synchronously (`commit`), so a process killed right after still finds them; a break whose end passed while the process was gone is recorded as completed.

## Consequences

- Kotlin: `BreakSession` (engine, window, call check, results), `BreakService` (foreground service), `BreakAlarms` (plan-based alarms). Permissions: `SYSTEM_ALERT_WINDOW`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`.
- Settings shows whether apps are blocked and opens the system screen to allow it.
- A second engine costs memory and a short start-up while it runs; it exists only during a break.
- With 20-20-20 breaks or active hours on and the app never opened, only one break is scheduled ahead.

> Resumen (ES): La capa que bloquea las apps en Android se dibuja con Flutter (un segundo motor con su propio punto de entrada) en una ventana `TYPE_APPLICATION_OVERLAY`; Kotlin (`BreakSession`) lleva el descanso. Se usa siempre en Android, también con la app abierta; la pantalla de descanso de la app queda para Windows y para cuando no hay permiso. Solo tiene salida de emergencia (mantener 3 s). Durante una llamada la capa se aparta, sin pedir permiso de teléfono (modo de audio). Primero se muestra la capa y luego el servicio en primer plano (exigencia de Android 15+). Una alarma exacta termina el descanso, avisa "Descanso terminado" (visible en la pantalla de bloqueo) y programa el siguiente según el plan que manda Dart. La app registra después los descansos que terminaron sin ella.
