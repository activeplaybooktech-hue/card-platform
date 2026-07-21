# Local Development

## First run

1. Install Owner-controlled prerequisites from `PREREQUISITES.md`.
2. Run `pnpm run doctor` and resolve every required missing tool.
3. Run `pnpm bootstrap`.
4. Install the approved Chromium test binary with `pnpm exec playwright install chromium`.
5. Start only the local services needed for the task.

## Ports

| Process | Default |
|---|---:|
| Core API | `3001` |
| Operator Web | `3002` |
| Public Web | `3003` |
| Storybook | `6006` |
| Supabase API | `54321` |
| Temporal | `7233` |

All endpoints bind to loopback by default. Environment files contain no production secrets. `dev:supabase` and `dev:temporal` start only local instances.

## Windows

Root orchestration uses Node `.mjs` scripts and PowerShell-safe package scripts. Bash and Make are not required. Enable long paths before dependency installation.
