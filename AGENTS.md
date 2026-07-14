# AGENTS.md - Production Platform Rules

## Mission
Implement the approved production baseline for the Dynamic Phygital Knowledge Card Platform. Do not invent product behavior. Contracts, migrations, ADRs and approved task briefs are authoritative.

## Repository layout
- `apps/family_mobile`: Flutter family application.
- `apps/operator_console`: Next.js operator console.
- `services/core_api`: NestJS/Fastify modular monolith.
- `workers/agent_worker`: structured AI-agent activities.
- `workers/media_worker`: image/video/audio/derivative jobs.
- `workers/prepress_worker`: SVG/PDF/proof/preflight.
- `workflows/temporal`: durable workflows and activities.
- `packages/contracts`: generated OpenAPI/JSON Schema clients/types.
- `packages/domain`: domain types and invariants.
- `packages/telemetry`: OpenTelemetry conventions.
- `supabase`: migrations, policies, seeds and tests.
- `infrastructure/terraform`: cloud resources.
- `docs/adr`: architecture decisions.
- `tasks`: approved Codex task briefs.

## Non-negotiable constraints
1. No runtime generative AI/media in child sessions.
2. No agent can approve or publish content, release or manufacturing order.
3. No child authentication account. Child profiles are dependent and minimal.
4. No camera-frame persistence by default.
5. No direct provider calls from mobile/web clients.
6. No business-critical direct PostgREST writes; use Core API. RLS remains enabled as defense-in-depth.
7. Do not disable RLS, constraints, signature verification or approval gates to make tests pass.
8. Do not update released masters/assets in place. Create a new version.
9. Public QR/Data Matrix identifiers never grant ownership; private activation is separate.
10. Owned digital core survives subscription expiration.
11. Every POST command uses idempotency and correlation IDs.
12. Every long-running workflow is retryable, idempotent and observable.
13. Every production asset has checksum, provenance, immutable storage path and release mapping.
14. Do not hard-code model/provider IDs in domain logic; use registry and gateway.
15. Do not place secrets in source, database rows, test fixtures or logs.
16. Synthetic data only in seeds and tests.
17. All architecture changes require a new/updated ADR.
18. All contract changes require versioning and compatibility analysis.
19. No autoplay; `SCREEN_HANDOFF` is mandatory after dynamic content.
20. No child score, ranking, diagnosis or “wrong answer” state.

## Workflow
1. Read the assigned task and referenced requirements.
2. Produce an implementation plan and file list.
3. Confirm contract/state/database dependencies from repository artifacts.
4. Implement the smallest vertical slice.
5. Add unit, contract, integration and negative tests.
6. Run formatter, linter, type checker, tests and security scans.
7. Update documentation, ADR and traceability.
8. Open a PR with migration/rollback notes and screenshots for UI changes.

## Required commands after repository bootstrap
The bootstrap task must replace placeholders with real commands. Expected command families:
- `pnpm lint`
- `pnpm typecheck`
- `pnpm test`
- `pnpm test:contract`
- `pnpm test:integration`
- `pnpm test:e2e`
- `pnpm db:reset`
- `pnpm db:test:rls`
- `flutter analyze`
- `flutter test`
- `terraform fmt -check`
- `terraform validate`

## Definition of Done
- Acceptance criteria pass.
- Required tests exist and pass.
- No high/critical security finding.
- Migration has rollback or forward-fix strategy.
- RLS tests cover any exposed family data.
- OpenAPI/JSON Schema validation passes.
- Trace/correlation and audit events are implemented.
- Failure, retry, timeout and fallback paths are tested.
- No unapproved behavior or scope expansion.
- Documentation and requirement traceability are updated.
