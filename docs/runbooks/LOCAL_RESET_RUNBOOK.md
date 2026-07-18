# Local Reset Runbook

## Safe reset scope

- `pnpm clean -- --dry-run` lists allowlisted build outputs.
- `pnpm clean` removes only those allowlisted paths after containment checks.
- `pnpm db:reset` resets the local Supabase instance only.
- Temporal development data is stored under `temporal-data/`; stop the local server before removing it manually.

Never target the workspace root, home directory, approved source documents, contract inputs, design evidence or production systems. A reset does not revoke real users or alter remote Supabase projects because CODEX-000 contains no remote project reference.
