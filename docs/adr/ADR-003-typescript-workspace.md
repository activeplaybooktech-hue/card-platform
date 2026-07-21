# ADR-003: TypeScript workspace

- Status: `ACCEPTED`
- Date: `2026-07-17`
- Decision source: Owner-approved CODEX-000 plan

Use pnpm `10.33.0`, Turborepo `2.10.5` and strict TypeScript `5.9.3`. Direct dependencies use exact versions and the lockfile fixes transitive resolution. Framework packages depend on portable domain/port packages, never the reverse. TypeScript 6.x was evaluated and rejected because the approved OpenAPI generator and Storybook Next adapter declare TypeScript 5.x peer support.
