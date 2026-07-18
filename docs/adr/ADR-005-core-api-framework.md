# ADR-005: Core API framework

- Status: `ACCEPTED`
- Date: `2026-07-17`
- Decision source: Owner-approved CODEX-000 plan

Use NestJS with the Fastify adapter as a modular monolith. Kysely is the future SQL boundary. CODEX-000 exposes health/readiness technical routes only and contains no business module implementation.
