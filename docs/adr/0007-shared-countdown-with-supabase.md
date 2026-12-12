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

### Details (decided 2026-12-11, when the sync work started)

- **Account:** email with a one-time code (Supabase email OTP), the same on Windows and Android, with no password and no browser redirect.
- **Conflicts:** the newest change wins. Settings and scheduler state are one JSON document each, stamped with the time of the change on the device; the server keeps an upload only if it is not older than what it has (`push_*` SQL functions). History events are only added, with an id made on the device; an event alike (same kind and outcome, within 2 minutes) to one already stored is dropped, since two devices showing the same break both record it.
- **What is shared:** settings, countdown (scheduler state) and history. Appearance stays per device.
- **Sleeping phone:** first without push: apps sync after each change, through realtime (kept open in the background), every 5 minutes, and when they come to the foreground. After testing, the owner chose to add push with Firebase Cloud Messaging so a phone with the app closed or asleep reacts at once: the sender computes the breaks and an Edge Function (`notify-devices`) sends them to the other devices' tokens; Android applies them natively.
- **Break in progress is shared:** a break that starts on one device, when due or with "Start break now", shows on every device for the time left (`SchedulerState.ongoingBreak`), and its outcome on one closes it on the others, Android overlay included.
- **Client:** the `supabase_flutter` package. The project URL and publishable key come from `app/supabase.json` (not in git) through `--dart-define-from-file`; without it, sync is off. Setup: [docs/en/sync-setup.md](../en/sync-setup.md).

## Consequences

- The `server/` folder with NestJS is no longer planned; the backend is a Supabase project (schema and policies kept in the repository).
- Sync becomes the next version after the MVP; roadmap updated.
- A phone whose app is closed only learns about changes when it wakes up, when its alarm fires or through a push message; this is part of the sync work.

> Resumen (ES): El PC y el celular comparten un solo contador. Como el planificador calcula el próximo descanso a partir de unas pocas marcas de tiempo y de los ajustes, basta con compartir eso: se usará Supabase (PostgreSQL en la nube, tiempo real y cuentas). El descanso salta en todos los dispositivos a la vez y terminarlo en uno lo termina en los demás. Cada dispositivo sigue funcionando sin conexión. Primero Android por su cuenta y después la sincronización. Reemplaza la API NestJS prevista en el ADR 0002.
>
> Detalles decididos al empezar (2026-12-11): cuenta con correo y código de un solo uso; gana el cambio más reciente (el historial solo se suma y un descanso repetido en dos dispositivos cuenta una vez); se comparten ajustes, contador e historial, no la apariencia; el descanso en curso se comparte (empezar ahora en uno lo empieza en todos); push con Firebase para el celular dormido (el emisor calcula los descansos, una función de Supabase los envía y Android los aplica en nativo); paquete `supabase_flutter`, con la URL y la clave en `app/supabase.json` fuera de git. Guía: [docs/es/configurar-sincronizacion.md](../es/configurar-sincronizacion.md).
