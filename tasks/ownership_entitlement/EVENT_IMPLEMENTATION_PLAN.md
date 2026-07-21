# Event Implementation Plan

Candidate schemas: `contracts/schemas/events/ownership-entitlement/1.2/`. Producers publish only after the business transaction and outbox row commit atomically.

| Task ID | Event group | Event IDs | Primary aggregate/order key |
|---|---|---|---|
| `TASK-OE-EVT-001` | Envelope, outbox and consumer protocol | All `EV-OE-001..031` | Event ID plus aggregate/source reference and version |
| `TASK-OE-EVT-002` | Ownership, activation and grants | `EV-OE-001..006;EV-OE-026;EV-OE-028` | Pack/credential/ownership/grant reference |
| `TASK-OE-EVT-003` | Subscription, Gift and Transfer | `EV-OE-007..015` | Subscription/gift/transfer/ownership reference |
| `TASK-OE-EVT-004` | Offline License | `EV-OE-016..018;EV-OE-029` | License lineage/source reference |
| `TASK-OE-EVT-005` | Remedy, Recall, dispute and Support | `EV-OE-019..025;EV-OE-027;EV-OE-030..031` | Adjustment/recall/case reference |
| `TASK-OE-EVT-006` | Projection consumers and reconciliation | All groups | Consumer inbox/dedupe key and source version |

## Producer rules

- Event payload, audit reference and state version originate from the committed transaction.
- Retry publishes the same event/outbox identity; it does not create a second business effect.
- Ordering is aggregate-scoped and checked by monotonic version. Stale events cannot restore expired/revoked access.
- Legacy 1.1 bridge events are emitted only after a committed 1.2 fact and never conflate ownership with shared/subscription access.
- Secrets, digests, unrestricted evidence, raw provider payloads and ChildProfile history are prohibited.

## Consumer rules

- Consumers validate envelope and payload schema version before processing.
- Duplicate delivery is idempotent; gaps/out-of-order versions are quarantined and reconciled.
- Entitlement projection invalidation is exact source/capability scoped.
- Recall and revoke consumers fail closed for the affected scope without deleting provenance.
- Consumer pause/replay is rehearsed before cutover and has no dependency on mutable production fixtures.

## Evidence

Schema validation, producer transaction test, duplicate/out-of-order consumer tests, privacy snapshot, replay drill, dead-letter handling and reconciliation counts are required for each event group.
