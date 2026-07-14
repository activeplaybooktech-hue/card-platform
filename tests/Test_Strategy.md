# Chiến lược kiểm thử production

## Test layers
- Unit: domain invariants, routing, policies, value objects.
- Contract: OpenAPI, JSON Schema, events, provider adapters.
- Database: migrations, constraints, version immutability, RLS isolation.
- Integration: payment webhook, activation atomicity, Temporal retry/signal, GCS checksums.
- E2E: order -> entitlement -> pack -> scan -> resolve -> episode -> handoff; operator -> factory -> release -> rollback.
- Offline/device: low-end Android, interrupted download, corrupt pack, stale edition.
- Security: authorization, IDOR, rate limit, webhook replay, prompt injection/tool abuse.
- AI/media: golden set, identity/anatomy/action accuracy, language, safety, cost.
- Physical: code readability, proof/preflight, batch traceability.
- DR: backup restore, release rollback, provider outage.

## Hard gates
No test may be waived for: cross-family isolation, unapproved content prevention, pack signature, agent no-publish, activation ownership, release rollback, critical safety handling.
