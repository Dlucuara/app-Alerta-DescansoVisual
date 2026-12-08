# Contributing / Cómo contribuir

## Workflow / Flujo de trabajo

1. Open or pick an issue. / Abre o toma un issue.
2. Create a short-lived branch: `feat/<issue>-short-name`, `fix/...`, `docs/...`.
3. Commit with [Conventional Commits](https://www.conventionalcommits.org/): `feat:`, `fix:`, `docs:`, `test:`, `chore:`.
4. Run `flutter analyze` and `flutter test` in `app/`; both must pass. / Ejecuta `flutter analyze` y `flutter test` en `app/`; ambos deben pasar.
5. Merge into `main` locally and push; CI runs again on `main`. / Haz merge a `main` en local y súbelo; el CI vuelve a correr en `main`.

## Documentation / Documentación

- Every user-facing doc exists in `docs/en` and `docs/es`. Update both in the same change.
- Cada documento existe en `docs/en` y `docs/es`. Actualiza ambos en el mismo cambio.
- Architectural decisions go in `docs/adr/NNNN-title.md`.

## Releases

Tag `vX.Y.Z` on `main`; update `CHANGELOG.md` first.
