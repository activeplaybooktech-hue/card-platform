# Dependency Order

## Critical path

```mermaid
flowchart TD
    G["Release co-signs, Change Requests and runtime bootstrap"] --> C["OpenAPI/event-schema freeze"]
    C --> D0["Idempotency, audit and outbox data primitives"]
    D0 --> O["OwnershipRight and ledger"]
    O --> A["Credential and atomic activation"]
    O --> H["Household grant and deterministic resolver"]
    H --> F["Offline License"]
    D0 --> P2["Subscription, Gift and Transfer"]
    D0 --> CSR["Remedy, Recall and Support"]
    A --> E["Events and projections"]
    H --> E
    F --> E
    P2 --> E
    CSR --> E
    A --> M["Flutter P0"]
    H --> M
    VR["Human visual review"] --> GOL["Implementation golden acceptance"]
    M --> GOL
    CR["Approved UI Change Requests"] --> OPS["Operator and future Phase-2 UI"]
    CSR --> OPS
    E --> Q["Contract, DB, RLS, security, recovery and performance gates"]
    GOL --> Q
    OPS --> Q
    Q --> CUT["Dual-read cutover and monitored rollout"]
```

## Ordered waves

| Wave | Work | Exit condition |
|---|---|---|
| 0 | Assign release reviewers; resolve affected CRs; authorize/bootstrap runtime repository paths and commands | Tooling paths exist; no policy inferred |
| 1 | Freeze candidate contracts and schema compatibility | Architecture/Security/Privacy reviews; generated contract checks pass |
| 2 | Implement idempotency/audit/outbox and expand migration | Transaction/failure tests and RLS design reviewed |
| 3 | Ownership, activation, grants and deterministic resolver | Atomic/concurrency/privacy/property tests pass |
| 4 | Subscription, Gift, Transfer, Offline, Remedy, Recall and Support | Dependency co-signs and lifecycle tests pass |
| 5 | Event consumers, projection/backfill and dual-read shadow | Replay/reconciliation and mismatch handling pass |
| 6 | Flutter P0 implementation; Operator/Phase-2 UI only if CR-approved | Accessibility/copy/security tests; human visual review before golden |
| 7 | Full RLS/security/performance/rollback gates | No unresolved High/Critical; drills recorded |
| 8 | Feature-flag cutover and monitored rollout | SLO, reconciliation and incident rollback criteria satisfied |

## Parallel lanes

- Contract validation, threat modeling and migration design may run together after Wave 0.
- Flutter deterministic widgets may start against frozen generated clients and fixtures, but cannot accept goldens before backend behavior and human review.
- Event consumers may be implemented in parallel by event group after envelope/outbox conventions are fixed.
- Operator source work cannot start until `CR-OE-IMP-002` is approved.
- New Phase-2 Family screen work cannot start until `CR-OE-IMP-003` is approved.

## Task

`TASK-OE-DEP-001` owns dependency validation, critical-path updates and release-gate status. It cannot declare a blocked task complete or reorder a safety/authorization gate behind production exposure.
