# Session Selection Event Model — Phase 2

- Status: `DRAFT_FOR_CONTRACT_REVIEW`
- Phase: `PHASE_2_CARD_SELECTION_MODEL`
- Owners: `MOD-SCAN; MOD-SESSION; MOD-AUDIT`
- Contract changes: `NOT AUTHORIZED`

## 1. Baseline

The programme state transition already defines:

```text
PLAY_SESSION / CARD_SELECTION
  --submit_cards by CAREGIVER, guard 1..max cards selected-->
PLAY_SESSION / CARD_RECOGNITION
  side effect: lock selection version
  invalid: 409 SESSION_STATE_CONFLICT, return current version
```

Current gaps:

- `session-event.schema.json` has `CARD_RECOGNIZED`, but no selection changed or selection submitted event.
- Its payload is unconstrained and has no selection-set/constraint/grammar provenance.
- `contracts/Event_Catalogue.csv` does not publish a Card Selection event.
- Generic `POST /v1/sessions/{sessionId}/events` does not by itself define server authorization or aggregate mutation semantics.

## 2. Event classification

| Name | Classification | When emitted | Notes |
|---|---|---|---|
| `CardSelectionUpdated` | Domain event only if CardSelectionSet is persisted | Add/remove/reorder/role mutation commits | One event with change category; no event for duplicate no-op |
| `CardSelectionSubmitted` | Session/domain event | Exact set version is accepted and Session transitions | Atomic with locked snapshot and state transition |
| `CARD_RECOGNIZED` | Existing session event | Recognition fact as currently defined | Must not be reused to imply selection submission without versioned contract |
| `selection_update_failed` | Telemetry/audit outcome | Mutation rejected | Not a success domain event |
| `selection_duplicate_ignored` | Telemetry | Duplicate creates no mutation | No domain event |

## 3. CardSelectionUpdated payload proposal

Minimum fields:

- `event_id`, `occurred_at`, `producer`, `schema_version`;
- `session_id`, `selection_set_id`, `selection_set_version`;
- `change_type`: logical `CREATED`, `CARD_ADDED`, `CARD_REMOVED`, `ORDER_CHANGED`, `ROLES_CHANGED`;
- affected safe selection/card/edition reference where required;
- source category;
- constraint/grammar profile version;
- mapping/status/compatibility versions for add;
- actor/service, idempotency and correlation references;
- audit provenance.

Prohibited:

- camera frame, full public code, activation secret;
- child media/raw child data;
- ownership/entitlement assertion;
- free-text role not defined by an approved grammar.

## 4. CardSelectionSubmitted payload proposal

Minimum fields:

- `event_id`, `occurred_at`, `schema_version`;
- `session_id`;
- `selection_set_id`, exact `submitted_version`, `submission_id`;
- ordered safe selection references;
- item source provenance and derived aggregate source category;
- approved role assignments if applicable;
- `constraint_profile_version`, `grammar_profile_version` if applicable;
- mapping/status/compatibility versions;
- prior Session state `CARD_SELECTION`;
- next Session state `CARD_RECOGNITION`;
- actor/service, idempotency, correlation and audit provenance.

The event must not contain Linker ResolutionResult, episode ID or Play Session playback state.

## 5. Ordering and idempotency

- Delivery ordering: per Session, then per CardSelectionSet version.
- Event idempotency: stable event ID plus aggregate/version/change identity.
- Identical submission replay returns the original submission and does not emit a second event.
- Different payload with reused idempotency key fails.
- Consumer deduplicates by event ID and rejects/regards stale aggregate versions according to contract.

## 6. Atomicity

One transaction or durable workflow boundary must:

1. verify actor, Session state, exact selection version and constraints;
2. revalidate critical edition/recall facts;
3. lock immutable submitted snapshot;
4. transition Session from `CARD_SELECTION` to `CARD_RECOGNITION`;
5. append audit/outbox and idempotency outcome.

Failure at any step leaves Session in `CARD_SELECTION` and emits no success event.

## 7. Recovery

| Failure | Required result |
|---|---|
| Stale selection version | Return current safe set/version; no transition/event |
| Session not in CARD_SELECTION | `SESSION_STATE_CONFLICT`; return authorized current state/version |
| Count/grammar invalid | Keep draft editable; explain safe next step; no transition |
| Recall/status changed | Block affected selection; keep Session in CARD_SELECTION |
| Audit/outbox unavailable | Roll back submission |
| Timeout after commit | Same idempotency replay returns committed submission |

## 8. Contract compatibility

A future contract task must decide:

- whether to version `session-event.schema.json` or publish dedicated event payload schemas;
- whether `CARD_RECOGNIZED` remains, is narrowed, or is complemented by new enum values;
- whether selection commands use explicit resource operations rather than generic client-appended events;
- backward compatibility for `session-plan.schema.json.physical_cards`;
- authorization and service identity for Session transition/event publication.

This Phase 2 document does not alter any existing schema.
