# ADR 0011: The timer stops by itself when the PC is not used

- Status: Accepted
- Date: 2026-12-22

## Context

A user who forgets to stop the timer and leaves can be blocked by a break hours later, in the middle of something important. The owner wants the timer to stop by itself after two hours without activity and to say so.

The PC knows when it was last used. Android does not know, with the app closed and without a sensitive permission; it can only see whether the screen is on when an alarm fires. No device knows whether the other one is in use.

## Options considered

| Option | Pros | Cons |
| --- | --- | --- |
| Each device goes quiet on its own | Breaks go on where the user is | The shared timer does not really stop; approximate on the phone |
| **The PC stops the timer everywhere** (chosen) | Simple and predictable; no permission, no server change | Someone who left the PC for the phone loses the breaks there too |
| Devices report their use to each other | Exact | Server endpoint, native upload, unreliable with the app closed |

## Decision

- After 2 h without use of the PC (fixed), the app saves the timer as stopped with the reason (`stoppedByInactivity`). Sync and push stop the other devices as for a manual stop.
- Full screen, microphone or camera in use (FR-14) counts as use, also when the "do not interrupt" setting is off.
- Time asleep counts: the timer stops when the PC wakes, before any overdue break shows.
- Time outside active hours does not count, so a timer limited to working hours survives the night.
- "Start" on any device, or the end of a pause, gives the two hours again.
- The notification shows when the user is back, not when the timer stops, so it is not missed.

## Consequences

- Without a PC, or with the app closed on it, nothing stops the timer. With the PC asleep, the phone keeps its breaks until the PC wakes.
- With two PCs on one account, the one left idle stops the timer of the one in use.
- A phone with the app closed stops silently; the reason shows in Home when it is opened.

> Resumen (ES): Tras 2 horas sin usar el PC, el contador se detiene en todos los dispositivos y se avisa al volver, con un botón para iniciarlo. Videos y reuniones cuentan como uso; el tiempo fuera del horario activo no cuenta. A cambio, quien deja el PC y sigue en el celular también se queda sin descansos ahí, y sin un PC encendido con la app abierta nada detiene el contador.
