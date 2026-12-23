# ADR 0003: Block other apps during breaks on Android with a full-screen overlay

- Status: Accepted (pending author review)
- Date: 2026-12-07

## Context

A notification is easy to ignore. On phone and tablet the author wants other apps to be unusable during a break so the rest actually happens. Android offers no public API for an ordinary app to lock the device to itself.

## Options considered

| Option | How it works | Can the user escape? | Requirements / risks |
| --- | --- | --- | --- |
| **Full-screen overlay** (chosen) | Foreground service draws a `TYPE_APPLICATION_OVERLAY` window over everything | Only by revoking the permission, the notification shade, or the emergency exit | `SYSTEM_ALERT_WINDOW` granted by the user in Settings |
| Accessibility service | Detects the foreground app and re-shows the block screen | Hard, unless the service is disabled | Google Play requires [prominent disclosure, consent and a declaration](https://support.google.com/googleplay/android-developer/answer/10964491) for non-accessibility use |
| Screen pinning (`startLockTask` without device owner) | Pins the app's screen | Yes, whenever they want ([Android docs](https://developer.android.com/work/dpc/dedicated-devices/lock-task-mode)) | Needs the user to confirm each time |
| Lock task mode (kiosk) | Device locked to allowlisted apps | No | Requires a device owner (managed/kiosk device); not suitable for a personal phone |

## Decision

Use a full-screen overlay drawn by a foreground service, with a 3-second hold emergency exit and no blocking of incoming calls. The accessibility service was left as an optional reinforcement to evaluate.

Update 2026-12-22: the owner ruled out the accessibility service. The overlay is enough in daily use, and the service needs a very sensitive permission and a Google Play declaration.

## Consequences

- Native Kotlin code in `app/android/` plus a platform channel to Dart.
- On Android 15+, a visible overlay is required before starting a foreground service from the background ([behavior changes](https://developer.android.com/about/versions/15/behavior-changes-15)); the flow must show the overlay first.
- The block is a personal commitment tool, not tamper-proof.
- Without the permission, the app falls back to notifications.

> Resumen (ES): En Android se bloquea el uso de otras apps con una capa a pantalla completa ("Mostrar sobre otras apps") desde un servicio en primer plano, con salida de emergencia. Fijar pantalla se puede quitar en cualquier momento y el modo kiosco exige un dispositivo administrado, así que se descartan. El AccessibilityService, que quedó como refuerzo opcional y se descartó el 2026-12-22, no se usa por las exigencias de Google Play.
