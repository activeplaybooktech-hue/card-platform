# Generated Code Policy

- Canonical inputs are versioned contracts and `design/tokens/active-playbook.tokens.json`.
- Generated output lives under an explicit `generated/` directory.
- Every generated text file starts with `DO NOT EDIT MANUALLY.`
- `pnpm generate` writes output; `pnpm generate:check` regenerates in memory and fails on drift.
- CI fails if generated code differs from canonical inputs.
- Generated output never edits approved OpenAPI/JSON Schema to make generation pass.
- Contract errors are reported as blockers with source paths.
- TypeScript contract types are generated in CODEX-000. Dart API client generation is documented/prepared but no production client is emitted until its generator is approved.
