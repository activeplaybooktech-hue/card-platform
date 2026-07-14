# Repository Baseline

```text
/
├── AGENTS.md
├── README.md
├── pnpm-workspace.yaml
├── turbo.json
├── docs/
│   ├── product/
│   ├── architecture/
│   ├── adr/
│   ├── security/
│   └── operations/
├── contracts/
│   ├── openapi/
│   ├── schemas/
│   └── events/
├── apps/
│   ├── family_mobile/
│   └── operator_console/
├── services/
│   └── core_api/
├── workers/
│   ├── agent_worker/
│   ├── media_worker/
│   └── prepress_worker/
├── workflows/
│   └── temporal/
├── packages/
│   ├── contracts/
│   ├── domain/
│   ├── linker/
│   ├── ui/
│   └── telemetry/
├── supabase/
│   ├── migrations/
│   ├── policies/
│   ├── seeds/
│   └── tests/
├── evals/
│   ├── golden/
│   ├── promptfoo/
│   └── media/
├── infrastructure/
│   └── terraform/
├── tasks/
└── .github/workflows/
```

## Bootstrap decisions
- Node.js LTS, TypeScript strict mode, pnpm workspaces, Turborepo or equivalent build graph.
- Core API: NestJS with Fastify adapter.
- Database migrations remain SQL-first and are applied through Supabase CLI.
- OpenAPI and JSON Schema are copied from the approved pack and validated in CI.
- Temporal worker code is isolated from domain services; activities call application services/tools.
- Flutter app consumes generated API types but maintains local SQLite/offline repository abstraction.
- All environments are separate: local, development, preview, staging, production.
