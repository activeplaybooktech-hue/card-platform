# CR-OCL-IMP-005 — State-Machine Completion

- Status: `OPEN_REQUIRES_BA_ARCHITECTURE_DECISION`
- Priority: `P0_IMPLEMENTATION_BLOCKER`
- Owners: BA Owner; Mobile Architecture; Entitlement; Safety
- Requirement change: `POSSIBLE_TRACE_OR_TRANSITION_ADDITION_AFTER_APPROVAL`

## Gap

P0 traceability names authoritative state machines that have no rows in `State_Transitions.csv`:

- `STORAGE_RESERVATION`;
- `CACHE_EVICTION_PLAN`;
- `SESSION_CONTENT_LEASE`;
- `LICENSE_REVOCATION_ENTRY`.

Implementers cannot invent lifecycle, guards, race precedence or invalid-transition behavior.

## Requested decision

Approve the missing transition rows or correct traceability to another existing authority. Each accepted row must include aggregate, from/to state, trigger, actor, guard, side effect, event classification, audit, invalid-transition response and Business Rule IDs.

## Required race coverage

- reservation expiry versus materialization;
- stale eviction plan versus new session pin;
- session lease acquire/release versus update/recall;
- stale license refresh versus append-only revocation version.

## Acceptance

No dead end or transition allows active/LKG/session content deletion, stale recall downgrade, speculative activation repair or partial Child Runtime exposure.
