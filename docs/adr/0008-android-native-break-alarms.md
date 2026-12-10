# ADR 0008: Native exact alarms for breaks on Android

- Status: Accepted
- Date: 2026-12-08

## Context

On Android the reminder must fire with the app closed (FR-03). Later, the same moment must start the overlay that blocks other apps (FR-10, [ADR 0003](0003-android-break-lock.md)), which is native code. Android may also delay ordinary alarms to save battery, sometimes by 10 minutes or more, which would also break the shared countdown with the PC ([ADR 0007](0007-shared-countdown-with-supabase.md)).

## Options considered

| Option | Pros | Cons |
| --- | --- | --- |
| **Native `AlarmManager` in Kotlin** (chosen) | One mechanism for the notification now and the overlay later; full control | Kotlin code and a platform channel to maintain |
| `flutter_local_notifications` `zonedSchedule` | Quick, already a dependency | Cannot start the overlay service, so a second mechanism would be needed later |

## Decision

- Dart sends the next break (time, kind, texts) to Kotlin through a method channel whenever it changes. Kotlin schedules one alarm with `AlarmManager` and stores it, so it is re-scheduled after a reboot.
- **Exact alarms** (`setExactAndAllowWhileIdle`) when the user allows "Alarms & reminders" (`SCHEDULE_EXACT_ALARM`, denied by default on Android 14+). Otherwise the app falls back to an inexact alarm (`setAndAllowWhileIdle`) and Settings shows that reminders may arrive late, with a button to grant the permission.
- When the alarm fires, a high-priority notification is shown ("Start break" opens the app, which shows the break screen because the break is due). In a later step the alarm starts the overlay service instead.
- While the app is in the foreground its own timer shows the break, so the alarm is cancelled; it is scheduled again when the app goes to the background, together with a silent ongoing notification whose countdown the system updates itself (`setUsesChronometer`).
- When a break starts, a second alarm is set for its end and posts a "Break over" notification with sound and vibration, even with the screen off. Skipping or snoozing cancels it. (Added 2026-12-10.)
- The notification permission (`POST_NOTIFICATIONS`, Android 13+) is requested at first start.

## Consequences

- Kotlin code in `app/android/` (`BreakAlarms`, alarm and boot receivers); Dart side behind a `BreakAlarms` interface in `app/lib/platform/`, with a no-op version for other platforms and tests.
- `USE_EXACT_ALARM` is not used: Google Play reserves it for alarm clock and calendar apps.

> Resumen (ES): En Android el aviso se programa con una alarma nativa en Kotlin (`AlarmManager`), que más adelante también arrancará la capa de bloqueo. Dart le pasa a Kotlin la hora del próximo descanso por un canal de plataforma. Se usan alarmas exactas si el usuario concede "Alarmas y recordatorios"; si no, alarmas normales que pueden llegar tarde y Ajustes lo avisa. Con la app abierta, su propio temporizador muestra el descanso y la alarma se cancela.
