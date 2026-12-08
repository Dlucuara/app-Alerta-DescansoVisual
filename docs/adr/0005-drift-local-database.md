# ADR 0005: Drift (SQLite) for local storage

- Status: Accepted
- Date: 2026-12-07

## Context

The MVP stores settings, scheduler state and break history on each device (ADR 0002). History must be queried by day (RF-09) and later aggregated for weekly statistics. Options considered: Drift on SQLite, `shared_preferences` plus a JSON file, and Isar/Hive.

## Decision

Use Drift (`drift`, `drift_flutter`; `drift_dev` and `build_runner` for code generation) with three tables:

- `settings`: one row (id 1), one typed column per setting.
- `scheduler_state`: one row (id 1) mirroring `SchedulerState`, so timers survive restarts.
- `break_events`: the full history, never pruned, indexed by time.

`BreakRepository` (`app/lib/data/`) converts between rows and the pure models in `core/`. Generated files (`*.g.dart`) are committed so CI does not need to run `build_runner`.

## Consequences

- Typed queries, reactive streams for the UI and versioned migrations.
- Code generation: after editing tables, run `dart run build_runner build` and commit the result.
- A new setting needs a schema migration (a new column).

> Resumen (ES): Usamos Drift sobre SQLite con tres tablas (ajustes y estado del planificador de una fila, e historial completo). Los archivos generados se suben al repositorio.
