# ADR 0002: Serverless MVP, sync in a later phase

- Status: Accepted
- Date: 2026-12-07

## Context

Reminders must work offline on each device. Cross-device sync is useful but not needed to get the health benefit.

## Decision

The MVP stores everything locally and each device runs its own schedule. Sync arrives in v0.3 with an own NestJS + TypeORM API in `server/`.

## Consequences

- Faster MVP, no hosting costs, no accounts.
- Settings must be configured on each device until v0.3.

> Resumen (ES): El MVP funciona sin servidor; la sincronización con una API NestJS + TypeORM llega en la v0.3.
