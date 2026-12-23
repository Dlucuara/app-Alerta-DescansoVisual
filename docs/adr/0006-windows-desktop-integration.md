# ADR 0006: Windows desktop integration

- Status: Accepted
- Date: 2026-12-07

## Context

On Windows the timer runs in-process (see architecture), so the app must keep running without a visible window, start with Windows, and get the user's attention when a break is due (RF-03, RF-08).

## Decision

- Packages: `tray_manager` (tray icon, tooltip with remaining time, menu), `window_manager` (show, restore, focus, always on top during a break), `launch_at_startup` (start with Windows) and `flutter_local_notifications` (Windows notifications; the same package will serve Android). We use their new native APIs, not the deprecated 0.5.x bridges.
- All of it lives behind the `DesktopShell` interface in `app/lib/platform/`; `WindowsShell` implements it and `NoopDesktopShell` is used on other platforms and in tests.
- Behaviour chosen by the owner: the window's close button hides the window to the tray (changed on 2026-12-07; it first quit the app) and only "Quit" in the tray menu ends it; during a break the close button does nothing, so a break cannot be dodged without skipping it; "Start with Windows" is on by default and can be turned off in Settings; when started with Windows (`--hidden`) the app starts hidden in the tray; when a break is due it shows a notification and brings the break screen to the front, on top of other windows until the break ends.
- The native runner (`app/windows/runner/`) allows a single instance (a second launch shows the existing window) and skips showing the window on start with `--hidden`.
- Since 2026-12-22 the break fills the monitor the window is on (`Window.isFullScreen`, no new dependency), with a setting per PC, on by default (owner's choice). Other monitors are not covered: that would need one more window, and engine, per monitor. While our own break is in full screen, the busy check (FR-14) only looks at the microphone and camera.
- The "start with Windows" preference is stored in the `desktop_settings` table (schema 5) and applied on every launch.

## Consequences

- Breaks reach the user while the window is hidden or minimized.
- Only release builds start with Windows (changed on 2026-12-07). A debug build started at sign-in stayed hidden in the tray, locked its own .exe (so `flutter run` could not rebuild it) and, through the single-instance check, made a new run show the old window. Debug and profile builds hide the switch and, on start, remove the entry if it points to their own .exe; an installed release's entry is left alone.
- Two more native-heavy dependencies (`nativeapi`) to keep up to date.

> Resumen (ES): En Windows usamos tray_manager, window_manager, launch_at_startup y flutter_local_notifications detrás de la interfaz `DesktopShell`. La X oculta la ventana en la bandeja (solo "Salir" cierra la app), arranca con Windows (oculta en la bandeja, desactivable) y al llegar un descanso muestra una notificación y la pantalla de descanso al frente. Una sola instancia.
