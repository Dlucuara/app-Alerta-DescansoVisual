# ADR 0001: Use Flutter for the client app

- Status: Accepted
- Date: 2026-12-07

## Context

The app must remind the user on a Windows PC and on Android phone and tablet, including when the app is closed. The author knows TypeScript (NestJS) and wants to learn a different stack.

## Options considered

| Option | One codebase for Windows + Android | Reminders with app closed | Needs a server |
| --- | --- | --- | --- |
| Flutter | Yes | Yes (Android local alarms; Windows tray app) | No |
| React Native + react-native-windows | Yes, with per-platform native modules | Yes | No |
| PWA | Yes, through the browser | Only via Web Push from a server | Yes |
| Electron/Tauri + separate Android app | No | Yes | No |

## Decision

Use Flutter (Dart).

## Consequences

- One codebase and UI for both targets; a chance to learn Dart.
- Android needs exact-alarm and notification permissions; some vendors restrict background work.
- On Windows the timer runs inside a tray app.

> Resumen (ES): Se usa Flutter por tener un solo código para Windows y Android, avisos con la app cerrada sin servidor y la oportunidad de aprender algo distinto.
