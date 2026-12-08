# ADR 0004: Riverpod for state management

- Status: Accepted
- Date: 2026-12-07

## Context

The UI needs to observe the break scheduler, settings and history, and the scheduler lives in pure Dart (`core/`) without Flutter imports. Options considered: Riverpod, Bloc and Flutter's built-in `ChangeNotifier`.

## Decision

Use `flutter_riverpod`. Providers live in `app/lib/ui/` (and `data/` where they wire repositories); `core/` stays free of Riverpod and Flutter. The app root is wrapped in `ProviderScope`.

## Consequences

- Providers can be overridden in tests, so the UI can be tested with fake schedulers and repositories.
- Less boilerplate than Bloc; scales better than `ChangeNotifier`.
- One more dependency to keep up to date.

> Resumen (ES): Usamos Riverpod (`flutter_riverpod`) para el estado de la interfaz; el núcleo `core/` no depende de Riverpod ni de Flutter.
