# Changelog

All notable changes to this project are documented here. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), versions: [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Project research, requirements, architecture and roadmap (English and Spanish).
- ADR 0001 (Flutter), ADR 0002 (serverless MVP) and ADR 0003 (Android app blocking during breaks).
- CI workflow skeleton.
- Flutter project in `app/` for Windows and Android (package id `com.dlucuara.descansovisual`), with `flutter_lints` and Riverpod.
- ADR 0004 (Riverpod for state management).
- Pure Dart core: break models and `BreakScheduler` (active break, optional 20-20-20, snooze, pause, active hours) with unit tests.
- Local storage with Drift (SQLite): settings, scheduler state and full break history, via `BreakRepository` (ADR 0005).
- ES/EN localization with `flutter_localizations` (ARB files).
- UI with bottom navigation: Home (countdown, start now, pause/resume, today's summary), break screen (dark, progress ring, random suggestion, snooze/skip), History by day and Settings.
- Appearance settings: dark mode and nine accent colors, applied with Material 3 seed colors and tested for WCAG AA contrast. Database schema 3 adds the `appearance` table.
- Windows integration (ADR 0006): tray icon with time left and menu, Windows notification and break screen in front when a break is due, start with Windows hidden in the tray (setting, on by default), single instance. The close button hides the window to the tray; "Quit" in the tray menu ends the app.
- New app icon (eye on a dark rounded square), generated for Windows and the tray with `app/tool/make_icons.py`. Database schema 5 adds `desktop_settings`.

- Break timer styles (FR-12): classic ring, retro 7-segment LCD (DSEG7 Classic font, SIL OFL, bundled in `app/assets/fonts`), analog kitchen-timer dial and minimal, chosen in Settings with a preview. Database schema 6 adds `appearance.timer_style`.

- Android break alarms (ADR 0008): a native `AlarmManager` alarm shows the break notification with the app closed and survives reboots; exact when "Alarms & reminders" is allowed, otherwise Settings warns that breaks may arrive late. Tapping the notification opens the break. Asks for the notification permission.
- ADR 0007: the PC and the phone will share one countdown through Supabase (next version).

### Fixed
- Light status bar icons on the dark break screen (Android).
- Pausing and resuming no longer restarts the countdown; it continues where it stopped. Database schema 4 stores when the pause started.
- A break started with the Home "Start break now" button now also keeps the window on top and disables the close button (no notification, since the user started it).

### Changed
- The app is now called **Off Screen** ("blink & rest"): app title, window, tray, notifications, Android label and Windows file info. Internal ids are unchanged (Android package id, `.exe` name, data folder `%APPDATA%\DescansoVisual`, notification and autostart id), so settings and history carry over.
- Only release builds start with Windows. Development builds hide the setting and remove an entry that points to themselves, so a hidden copy no longer blocks `flutter run`.
- Active hours (RF-07) are now an optional "Limit to a schedule" setting, off by default, so breaks happen every hour at any time. Database schema 2 adds the setting; existing databases are migrated.
- Bigger break countdown: 300 px ring (shrinks on narrow screens) with larger, fixed-width digits.
