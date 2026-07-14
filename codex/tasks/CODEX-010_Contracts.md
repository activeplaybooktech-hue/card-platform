# CODEX-010 - Contracts Package

## Objective
Install and validate OpenAPI 3.1.1, JSON Schema Draft 2020-12 and domain-event schemas.

## Deliverables
- Contract package and generated TypeScript/Dart types where safe.
- Schema validators at API boundaries.
- OpenAPI lint and breaking-change check.
- Example fixtures validated in CI.
- Versioning policy and compatibility test.

## Acceptance criteria
- All provided examples validate.
- Invalid unknown fields are rejected for strict domain commands.
- Operation IDs are unique.
- No generated client bypasses Core API authorization.
- Contract change creates a CI-visible compatibility report.
