# ADR 0014: MSIX package for the Microsoft Store

- Status: Accepted
- Date: 2026-12-30

## Context

The Microsoft Store is free for individual developers and signs MSIX packages, so users see no "unknown publisher" warning. A packaged app has an identity and its own storage, and the way the app starts with Windows ([ADR 0006](0006-windows-desktop-integration.md)) does not suit it: inside a package, `nativeapi` puts a shortcut in the Startup folder with a path that changes with each update.

## Options considered

| Option | Pros | Cons |
| --- | --- | --- |
| **`msix` package** (chosen) | The settings are a few lines in `pubspec.yaml`; one command builds and packs; development only | One more dev dependency |
| Manifest and `makeappx` by hand | No dependency | A manifest, icons in many sizes and a script to maintain |
| Installer (EXE) | No package identity to deal with | Needs a paid certificate |

## Decision

- `dart run msix:create` builds the package with `msix_config` from `app/pubspec.yaml`.
- The package declares a **startup task**, off by default. The app turns it on or off with the Windows API `StartupTask` (`app/windows/runner/startup_task.cpp`, called with `dart:ffi`). Outside the package the registry is still used.
- If the user turned the app off in Windows, Windows does not let the app turn itself on. The switch in Settings then opens Windows' startup settings.
- Windows 10 version 2004 (build 19041) or later, the first that can start the app with `--hidden`.

## Consequences

- Data of a new installation lives inside the package, and uninstalling deletes it. If `%APPDATA%\DescansoVisual` already exists, the app keeps using it, and uninstalling does not delete it.
- The store asks why the app needs `runFullTrust`: every Flutter app for Windows does.
- The package's identity has to match Partner Center.

> Resumen (ES): La app se empaqueta como MSIX con el paquete `msix` (solo desarrollo) y la tienda la firma. En el paquete, iniciar con Windows usa la tarea de inicio oficial (`StartupTask`) en lugar del registro. Los datos de una instalación nueva viven dentro del paquete y se borran al desinstalar; si ya existía `%APPDATA%\DescansoVisual`, se sigue usando esa carpeta. Requiere Windows 10 2004 o posterior.
