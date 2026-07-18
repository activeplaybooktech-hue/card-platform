# Core API local rules

- Keep the service a modular monolith; add modules only from an approved task.
- Contract changes start in `contracts/` and require compatibility analysis.
- Commands require correlation and idempotency headers. Health probes are the only CODEX-000 routes.
- Do not connect to a remote database, provider, or production telemetry backend.
