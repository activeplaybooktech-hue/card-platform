# ADR-002: Monorepo strategy

- Status: `ACCEPTED`
- Date: `2026-07-17`
- Decision source: Owner-approved CODEX-000 plan

Use one Git repository with independent pnpm/Turborepo and Dart Pub Workspace graphs. Root Node scripts provide cross-platform orchestration. This keeps contracts and tokens version-aligned without making Turborepo manage Flutter internals.
