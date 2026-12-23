# ADR 0010: Time away from the PC when a phone is linked

- Status: Accepted
- Date: 2026-12-22

## Context

The roadmap planned to remind only on the device in use. The owner rejected that: resting from the PC is no use if the phone can be used at once, so a break keeps blocking every device ([ADR 0007](0007-shared-countdown-with-supabase.md)).

There was a gap of the same kind. On Windows, time without input counts as a break (FR-13), and five minutes on the phone looked the same as five minutes of rest: the count started over on every device.

## Options considered

| Option | Pros | Cons |
| --- | --- | --- |
| **Count only a break that came due while away** (chosen) | No permission, no server change, no battery use; works with the phone's app closed | A real walk before the break is due no longer restarts the count |
| The phone samples its screen and reports it | Real walks count | New server endpoint, some battery, unreliable with the app closed |
| Usage access permission on Android | Exact | Very sensitive permission; the data must still reach the PC |

## Decision

- With a phone or tablet linked, time away counts only as a break that came due after the user left and could run whole before they came back (`BreakScheduler.restFrom` with `phoneLinked`). The phone follows the same schedule, so its own alarm blocked it then.
- "Linked" means the account has a push token from another device. The PC asks on each history sync; row level security already allows it. While signed in and without an answer yet, it assumes there is one.
- Without a linked phone nothing changes.

## Consequences

- The PC does not check that the phone really was blocked: with Do Not Disturb on, or after the emergency exit, the time away still counts.
- A phone without push (no Firebase) is not seen as linked. One that is lost or switched off stays linked until it signs out or its token expires.
- If real walks not counting bothers in daily use, the phone's report can be added on top.

> Resumen (ES): El descanso sigue bloqueando todos los dispositivos. Con un celular vinculado, ausentarse del PC solo cuenta como descanso si en ese tiempo llegó la hora de uno y pudo pasar completo, porque el celular también se bloqueó con su propia alarma. No necesita permisos ni cambios en el servidor; a cambio, una caminata antes de la hora ya no reinicia el contador.
