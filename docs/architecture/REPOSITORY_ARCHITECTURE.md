# Repository Architecture

## Baseline

The repository is a single Git monorepo with two independent workspace graphs:

- pnpm + Turborepo for TypeScript/React/NestJS/workers/tools;
- Dart Pub Workspace for Flutter applications and Dart packages.

Turborepo does not manage Flutter internals. Cross-platform Node scripts expose stable root commands and call Flutter/Dart explicitly.

## Runtime boundaries

- `apps/family_mobile`: offline-first Flutter shell. It has no production auth, camera or API implementation in CODEX-000.
- `apps/operator_web`: Next.js App Router shell with headless Refine and Storybook.
- `apps/public_web`: Next.js public/checkout development shell without price, claim or payment behavior.
- `services/core_api`: NestJS/Fastify modular monolith. Only health/readiness technical routes exist.
- `workers/**`: provider-free process shells.
- `temporal`: hello workflow and fake activity only.
- `packages/ts/**` and `packages/dart/**`: portable contracts, ports, errors, design primitives and testing fakes.
- `supabase`: local-only configuration and test harness. Approved source migrations remain in `data/` and are not activated here.
- `infrastructure/terraform`: validation foundation without cloud provider/resources.

## Dependency direction

Applications depend on shared packages. Shared domain/foundation packages do not depend on applications, providers, UI frameworks or infrastructure. Provider SDKs are absent. Business clients never write directly to PostgREST.

## Naming reconciliation

CODEX-000 uses `operator_web`, `packages/ts`, `packages/dart`, `workers/workflow_worker` and root `temporal/` as specified by the approved task. Root `AGENTS.md` is updated to describe the implemented tree; no existing source document is moved or renamed.
