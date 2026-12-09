# ADR 0007: Shared countdown across devices with Supabase

- Status: Accepted
- Date: 2026-12-08
- Supersedes: the "own NestJS + TypeORM API in v0.3" part of [ADR 0002](0002-serverless-mvp.md)

## Context

The owner uses the app on a Windows PC and an Android phone at the same time. Each device running its own schedule means two different countdowns: a break taken on the PC does not reset the phone, and vice versa. The owner wants one countdown: when the app starts on the PC, the next break on the phone is at the same time.

The scheduler already helps: it does not keep a running timer. The next break is computed from a few timestamps (`SchedulerState`: last breaks, snooze, pause) plus the settings. If every device shares that state and the settings, they all compute the same next break; nothing has to be sent every second.

## Options considered

| Option | Pros | Cons |
| --- | --- | --- |
| **Supabase** (chosen) | Hosted PostgreSQL, auth and realtime changes; free tier; Flutter package works on Windows and Android | Depends on a third-party service; free projects pause after a week without use |
| Own NestJS + TypeORM API | Full control; the original plan | Server, accounts and sync to write and host; much slower to deliver |
| Firebase | Realtime database and push in one place | Limited Flutter support on Windows, which is half the app |
| Local network only | No cloud, no account | Does not sync away from home (mobile data) |

## Decision

- Use **Supabase** to share the scheduler state, the settings and the break history between the owner's devices.
- **A break fires on every device at the same time.** Completing, snoozing or skipping it on one device ends it on the others, so the break cannot be dodged by switching screens.
- Each device keeps working offline from its local Drift database; sync applies changes when there is a connection.
- Build order: Android works on its own first (alarms, notifications, app blocking), then sync.
- Details still to decide (account type, conflict rule, how a sleeping phone learns about a change made on the PC) will be settled when the sync work starts.

## Consequences

- The `server/` folder with NestJS is no longer planned; the backend is a Supabase project (schema and policies kept in the repository).
- Sync becomes the next version after the MVP; roadmap updated.
- A phone whose app is closed only learns about changes when it wakes up, when its alarm fires or through a push message; this is part of the sync work.

> Resumen (ES): El PC y el celular comparten un solo contador. Como el planificador calcula el próximo descanso a partir de unas pocas marcas de tiempo y de los ajustes, basta con compartir eso: se usará Supabase (PostgreSQL en la nube, tiempo real y cuentas). El descanso salta en todos los dispositivos a la vez y terminarlo en uno lo termina en los demás. Cada dispositivo sigue funcionando sin conexión. Primero Android por su cuenta y después la sincronización. Reemplaza la API NestJS prevista en el ADR 0002.
