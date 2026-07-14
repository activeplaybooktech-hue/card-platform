# CODEX-000 - Repository Bootstrap

## Objective
Create the production repository skeleton without implementing product behavior.

## Inputs
- `AGENTS.md`
- `Repository_Baseline.md`
- approved contracts and SQL baseline

## Deliverables
- Monorepo/workspace structure.
- TypeScript strict configuration, lint/format/typecheck/test commands.
- NestJS/Fastify Core API health endpoint.
- Next.js Operator Console shell and Storybook.
- Flutter Family App shell with environment configuration.
- Local Supabase configuration and migration runner.
- Temporal local development configuration with a hello workflow.
- OpenTelemetry local traces.
- CI workflows for lint/typecheck/test/contracts/SQL/Flutter/Terraform.
- README with exact commands.

## Acceptance criteria
1. Fresh clone can bootstrap using documented commands.
2. CI runs without production credentials.
3. No service-role key is exposed to clients.
4. Contracts validate in CI.
5. Synthetic seed only.
6. `AGENTS.md` contains actual commands after implementation.
7. No business endpoint beyond health/readiness is invented.
