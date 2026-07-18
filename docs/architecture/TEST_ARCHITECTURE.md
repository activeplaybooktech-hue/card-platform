# Test Architecture

| Layer | Foundation |
|---|---|
| TypeScript unit | Vitest; invariants, values, ports and fakes |
| Contract | OpenAPI parser, JSON Schema 2020-12, event mapping and codegen drift |
| API | Injected Nest/Fastify tests for health/readiness and route allowlist |
| Web component | Testing Library/Vitest, Storybook stories and accessibility addon |
| Web smoke | Playwright against local Operator/Public shells |
| Flutter unit/widget | `flutter_test`, native golden matching and deterministic fixtures |
| Motion safety | reduced-motion, no-autoplay and handoff-state tests |
| Database | Supabase local SQL harness and negative RLS isolation |
| Temporal | hello workflow/fake activity and retry/idempotency smoke |
| Security | Gitleaks, dependency audit and logging redaction tests |
| Infrastructure | Terraform format/validate without provider credentials |

Golden files are test renders, not approved visual baselines. Baseline approval remains `HUMAN_ONLY`.
