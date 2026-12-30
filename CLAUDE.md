# CLAUDE.md

**Off Screen** ("blink & rest"; formerly Descanso Visual): eye-break reminder app for Windows and Android (phone + tablet), built with Flutter. Internal ids keep the old name (`descansovisual`, `DescansoVisual`) so data and settings carry over; do not rename them. Owner: David (`Dlucuara`). Talk to David in Spanish.

## Working agreement (most important)

- **David makes every design and implementation decision.** Propose options with trade-offs and a recommendation, then ask before choosing a package, architecture change, UI design, data model or new dependency.
- Small, focused changes; explain what you changed and why.
- Git flow (David works alone, no PRs): work on a branch, run `flutter analyze` + `flutter test` locally, and merge into `main` locally only when David asks. Push only when David asks.

## Stack

- Client: Flutter (Dart) in `app/`, targets `windows` and `android` only.
- Sync with Supabase (shared countdown; a break fires on every device at once). See ADR 0007 and `docs/en/sync-setup.md`. Project URL/key in `app/supabase.json` (git-ignored), passed with `--dart-define-from-file=supabase.json`; without it sync is off. Push to Android via Firebase: `app/android/app/google-services.json` (git-ignored) and the `notify-devices` Edge Function in `supabase/functions/`.
- Decisions: `docs/adr/` (0001 Flutter, 0002 serverless MVP, 0003 Android break lock, 0004 Riverpod, 0005 Drift, 0006 Windows integration, 0007 shared countdown with Supabase, 0008 Android native alarms, 0009 Android break overlay, 0010 away with a phone linked, 0011 stop when inactive, 0012 captcha in the browser, 0013 test account with a password, 0014 Microsoft Store package).

## Layout

```
app/lib/core/      pure Dart: models + break scheduler (no Flutter imports, unit tested)
app/lib/data/      Drift database + BreakRepository (generated *.g.dart is committed)
app/lib/platform/  DesktopShell: WindowsShell (tray, notifications, autostart) / Noop; BreakAlarms: Android native alarms + overlay / Noop
app/lib/sync/      SyncService, SyncBackend (Supabase / test fake), JSON codec
app/lib/ui/        screens
app/android/       native Kotlin (overlay foreground service, platform channel)
site/              static site on GitHub Pages (captcha page)
supabase/          sync schema, RLS policies and functions (SQL migrations)
docs/en, docs/es   bilingual docs; docs/adr for decisions
```

Android package id: `com.dlucuara.descansovisual`. State management: Riverpod (providers outside `core/`).

## Commands (run from `app/`)

```
flutter pub get
flutter analyze
flutter test
dart run build_runner build   # after changing Drift tables; commit the *.g.dart
flutter run -d windows   # or an Android device id
```

CI (`.github/workflows/ci.yml`) runs analyze + test on every push to `main` (and on PRs).

## Product rules

- Default breaks (configurable): **active break every 60 min for 5 min** (main, per David's optometrist + OSHA); **20-20-20 micro break** (every 20 min, 20 s) optional, off by default. Evidence: `docs/en/research.md`.
- Android: during a break, block other apps with a full-screen `TYPE_APPLICATION_OVERLAY` drawn by a foreground service; emergency exit (hold 3 s); never block incoming calls; fall back to notifications if the permission is denied. See ADR 0003 and `docs/en/architecture.md`.
- Windows: tray app that runs the timer in-process.
- MVP scope and acceptance criteria: `docs/en/requirements.md`. Roadmap: `docs/en/roadmap.md`.

## Documentation

- Every user-facing doc exists in **both** `docs/en/` and `docs/es/` (and `README.md` / `README.es.md`). Update both in the same change.
- New architectural decision → new ADR `docs/adr/NNNN-title.md` (English, with a short Spanish summary).
- Add notable changes to `CHANGELOG.md` under `[Unreleased]`.

## Conventions

- Conventional Commits: `feat:`, `fix:`, `docs:`, `test:`, `refactor:`, `chore:`.
- Branches: `feat/<issue>-short-name`, `fix/...`, `docs/...`.
- Code, identifiers and code comments in English; UI strings localized in `app/lib/l10n/*.arb` (ES, EN, PT, FR, DE, IT: a new string needs all six).
- Keep `core/` free of Flutter and platform imports; add unit tests for scheduler logic.
