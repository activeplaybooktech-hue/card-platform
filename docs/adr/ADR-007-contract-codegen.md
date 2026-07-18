# ADR-007: Contract validation and code generation

- Status: `ACCEPTED`
- Date: `2026-07-17`
- Decision source: Owner-approved CODEX-000 plan

Validate OpenAPI 1.0/1.1 and JSON Schema Draft 2020-12 before generating TypeScript types. Generated output has an immutable header and CI drift check. Contract source is never rewritten to satisfy a generator.
