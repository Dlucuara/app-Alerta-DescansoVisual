# Contributing / Cómo contribuir

## Workflow / Flujo de trabajo

1. Open or pick an issue. / Abre o toma un issue.
2. Create a short-lived branch: `feat/<issue>-short-name`, `fix/...`, `docs/...`.
3. Commit with [Conventional Commits](https://www.conventionalcommits.org/): `feat:`, `fix:`, `docs:`, `test:`, `chore:`.
4. Open a Pull Request; CI must pass (`flutter analyze`, `flutter test`).
5. Squash merge into `main`.

## Documentation / Documentación

- Every user-facing doc exists in `docs/en` and `docs/es`. Update both in the same PR.
- Cada documento existe en `docs/en` y `docs/es`. Actualiza ambos en el mismo PR.
- Architectural decisions go in `docs/adr/NNNN-title.md`.

## Releases

Tag `vX.Y.Z` on `main`; update `CHANGELOG.md` first.
