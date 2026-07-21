# Backend Task Breakdown

Target after runtime bootstrap: `services/core_api`, `packages/domain`, generated contract types and approved workflow adapters. This file authorizes planning only.

| Task ID | Slice | Canonical scope | Dependency/gate |
|---|---|---|---|
| `TASK-OE-BE-001` | Command foundation | Idempotency fingerprint/outcome, correlation/causation, expected version, immutable audit and transactional outbox | Runtime bootstrap; Architecture/Security review |
| `TASK-OE-BE-002` | OwnershipRight and ledger | `OE-SF-001`; own-safe reads; provenance; append-only state changes | DB core; `API-OE-001..002`; events `EV-OE-002..003` |
| `TASK-OE-BE-003` | Pack activation and dispute | `OE-SF-002`; credential lifecycle; atomic claim; status/retry; privacy-safe dispute | Physical provenance; recent auth; DB activation; `SEC-OE-001..005` |
| `TASK-OE-BE-004` | Household access and resolver | `OE-SF-003`; owner-confirmed grants; immutable-snapshot merge; cache/version invalidation | Identity membership/ChildProfile scope; `SEC-OE-007;SEC-OE-010` |
| `TASK-OE-BE-005` | Subscription | `OE-SF-004`; verified source facts; grace/expiry; preserve owned core | Commerce reconciliation; `CR-OE-IMP-001`; Legal/Finance gate |
| `TASK-OE-BE-006` | Gift | `OE-SF-005`; prepare/revoke/claim; participant privacy | Commerce/identity dependencies |
| `TASK-OE-BE-007` | Transfer | `OE-SF-006`; two-party acceptance; cooling-off; conflict guard; history exclusion | Recent auth; grant/license revocation; `SEC-OE-006` |
| `TASK-OE-BE-008` | Offline License | `OE-SF-007`; signed bounded issue/refresh/revoke/replace | Key service; device versions; `SEC-OE-009` |
| `TASK-OE-BE-009` | Mandatory remedy and chargeback | `OE-SF-008`; verified exact effect; append-only correction; appeal | Commerce/Legal signed facts; no voluntary-refund command |
| `TASK-OE-BE-010` | Recall | `OE-SF-009`; independently approved exact-scope Safety projection | `OE-ODG-021` release co-sign; Safety workflow |
| `TASK-OE-BE-011` | Support Adjustment | `OE-SF-010`; masked read; proposal; independent approval; workflow application | SoD; `SEC-OE-008;SEC-OE-012` |

## Backend implementation rules

- Aggregate commands acquire locks in deterministic order and commit business state, ledger, audit, outbox and idempotency outcome atomically.
- Side-effect-free resolver reads an immutable evaluation snapshot and never grants, revokes or transfers rights.
- Unknown actor/service/resource mapping is deny-by-default and avoids existence disclosure.
- Legacy 1.1 adapters cannot promote shared/subscription access to ownership or honor a claimant override.
- Provider, Safety and Identity dependencies enter through versioned, allowlisted interfaces; browser redirects and client claims are never authoritative facts.
- Every task uses its complete reference and DoR/DoD row in `IMPLEMENTATION_TASK_REGISTER.csv`.

## Backend completion gate

No backend task is `DONE` until its unit, state, concurrency, negative-authorization, audit/outbox, contract, integration, recovery and observability evidence is linked in the implementation trace overlay.
