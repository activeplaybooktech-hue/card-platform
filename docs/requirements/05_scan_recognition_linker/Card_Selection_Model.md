# Card Selection Model — Phase 2

- Status: `DRAFT_FOR_OWNER_REVIEW`
- Phase: `PHASE_2_CARD_SELECTION_MODEL`
- Parent Use Case: `UC-SCAN-001`
- Primary subflows: `UC-SCAN-001.03; UC-SCAN-001.04`
- Boundary: `MOD-SCAN ↔ MOD-SESSION`
- Production implementation: `NOT AUTHORIZED`

## 1. Purpose

Định nghĩa logical aggregate dùng để gom các thẻ đã được xác thực từ camera, manual và digital library; giữ thứ tự/provenance; chống duplicate; áp dụng constraint profile; và submit đúng một immutable selection version vào Play Session.

Model này không quyết định quan hệ tri thức, truth/safety, resolution type, episode hoặc entitlement.

## 2. Boundary

```text
Validated Card Reference
  → CardSelection
  → CardSelectionSet(version)
       ├─ add/remove/reorder
       ├─ assign role when an approved grammar requires it
       ├─ validate SelectionConstraintProfile
       └─ submit immutable version
            → Session selection event
            → CARD_RECOGNITION

CardSelectionSet ─X→ ownership
CardSelectionSet ─X→ entitlement
CardSelectionSet ─X→ Linker truth
```

## 3. Aggregate root

| Field | Requirement |
|---|---|
| `selection_set_id` | Opaque stable ID |
| `session_id` | Required when attached to Play Session; exact authorized session |
| `version` | Monotonic non-negative integer |
| `status` | Logical lifecycle `DRAFT`, `SUBMITTING`, `SUBMITTED`, `SUPERSEDED`, `CLOSED` |
| `selections` | Ordered unique active CardSelection list |
| `constraint_profile_version` | Version used for minimum, maximum, roles and order validation |
| `created_at`, `updated_at` | Server-authoritative timestamps when persisted |
| `submitted_version` | Immutable version accepted by Session, if any |
| `submission_id` | Opaque idempotent submission reference, if any |

## 4. CardSelection

| Field | Requirement |
|---|---|
| `selection_id` | Opaque stable identity within the aggregate |
| `physical_card_id` | Validated opaque PhysicalCardID |
| `physical_edition_id` | Edition used by validation |
| `source` | `CAMERA`, `MANUAL` or `DIGITAL_LIBRARY`; `HYBRID` is aggregate provenance, not an item source |
| `ordinal` | Zero- or one-based representation is a contract decision; logical order must be total and deterministic |
| `selection_role` | Optional until an approved grammar profile requires it; values cannot be invented before OD-023 |
| `selected_at` | Server/client time treatment must be defined by contract; not used as semantic truth by itself |
| `mapping_version` | Public-card mapping version |
| `edition_status_version` | Edition/recall projection version |
| `compatibility_policy_version` | Compatibility decision version |

## 5. Aggregate invariants

1. At least one active selection is required to submit, inherited from `1..max cards selected`.
2. No duplicate active PhysicalCardID in one set.
3. Every active selection passed mapping, edition, recall and compatibility validation.
4. The list has one deterministic total order.
5. Camera/manual/digital source does not change safety or semantic authority.
6. A submitted version is immutable; later edits create a newer draft version and supersede, never mutate, the submitted snapshot.
7. Every persisted mutation is version-guarded, idempotent and correlated.
8. Submission and the Session transition/event are atomic or fail with no partial state.
9. The set contains no ownership or entitlement assertion.
10. Linker cannot consume a draft/stale/unvalidated version.

## 6. Selection sources and hybrid provenance

`HYBRID` means one CardSelectionSet contains active selections from more than one item source. It is derived from item provenance:

```text
one source category       → CAMERA | MANUAL | DIGITAL_LIBRARY
more than one category    → HYBRID
```

Rules:

- Item source is immutable after creation; replacing source creates a new selection/change.
- Hybrid does not create a fourth item-level source value.
- Same PhysicalCardID from two sources is still one active selection.
- Reordering does not change item source.
- Telemetry may record aggregate source category without raw identifiers.

## 7. Order model

- CardSelectionSet preserves explicit total order.
- Add defaults to an append-like deterministic position unless an approved grammar/profile requires a different placement.
- Reorder is an explicit versioned mutation, never an unrecorded client display change.
- Scan detection order, UI grid order and semantic role order are distinct concepts.
- Linker receives the submitted order and grammar profile/version; it must not reconstruct order from event arrival time.
- `[OWNER DECISION REQUIRED] OD-023` blocks whether order alone carries semantics or named roles are required.

## 8. Role model

SelectionRole is a profile-governed label attached to a selection, not a Household authorization role.

Before OD-023:

- no canonical role enum is approved;
- role cannot be inferred from card topic, camera order, age or UI position;
- client cannot submit arbitrary free-text role as domain truth;
- role UI/copy and required/optional behavior remain blocked;
- test fixtures use role-neutral cards or decision tables, never hard-code a production grammar.

## 9. Maximum-card model

The baseline establishes `1..max`, but not the maximum value.

Logical constraint profile:

| Field | Status |
|---|---|
| `minimum_cards` | `1`, inherited from State Transition Matrix |
| `maximum_cards_by_age_band` | `[OWNER DECISION REQUIRED] OD-024` |
| `maximum_cards_by_mode` | Not approved; do not infer |
| `allowed_roles` | `[OWNER DECISION REQUIRED] OD-023` |
| `required_role_pattern` | `[OWNER DECISION REQUIRED] OD-023` |
| `order_semantics` | `[OWNER DECISION REQUIRED] OD-023` |
| `profile_version` | Required |

No client constant, OpenAPI `maxItems=6`, prototype count or example may be treated as Product approval. When the maximum is unknown, submission is blocked rather than silently accepting an arbitrary count.

## 10. Commands

| Command | Required intent | Result |
|---|---|---|
| `CreateSelectionSet` | Session/context and constraint-profile reference | Empty draft version |
| `AddCardSelection` | Validated card/edition/provenance, expected version | New draft version or duplicate no-op |
| `RemoveCardSelection` | Selection ID, expected version | New draft version |
| `ReorderCardSelections` | Complete ordered selection-ID list, expected version | New draft version |
| `AssignSelectionRoles` | Complete approved role assignment, grammar/profile version, expected version | New draft version; blocked until OD-023 |
| `SubmitCardSelectionSet` | Selection-set ID, expected version, constraint profile/version | Immutable submitted version and Session transition |

Every persisted POST command requires idempotency and correlation. Reusing a key with a different fingerprint fails without side effect.

## 11. Validation order

1. Authorize actor and exact Session/resource scope.
2. Validate command shape and idempotency fingerprint.
3. Load current aggregate/version.
4. Verify every referenced selection still passes critical edition/recall/compatibility guards.
5. Verify uniqueness.
6. Verify complete order.
7. Verify role grammar if the approved profile requires roles.
8. Verify minimum and maximum for the Session age/profile.
9. Commit mutation or submission atomically with audit/outbox.

Safety/recall checks precede age-specific maximum routing when a card has become unsafe.

## 12. Submission snapshot

Submission locks:

- ordered selection IDs and safe card/edition references;
- item sources and derived hybrid category;
- role assignments, if approved and applicable;
- mapping/status/compatibility versions;
- constraint and grammar profile versions;
- aggregate version;
- actor/service, correlation and idempotency references;
- submitted time and Session state transition provenance.

It does not lock ownership as a fact and does not by itself authorize playback.

## 13. Concurrency and recovery

- Concurrent mutations serialize by optimistic version or aggregate lock.
- Stale mutation returns current safe version; no lost update.
- Submit racing with edit has one winner; either submitted exact version or edit commits and submit conflicts.
- Identical submit replay returns the same submission/Session outcome.
- Audit/outbox failure rolls back the mutation/transition.
- Session state conflict returns current state/version; no second event.

## 14. Privacy

- Store opaque card/edition/session references and minimum provenance.
- Do not store camera frame, full public code, child media, activation secret or entitlement assertions.
- Telemetry uses count buckets/source/change/outcome categories; no ordered raw identifiers.
- Session-linked selection retention requires an approved Session/Privacy schedule.

## 15. Contract gaps

- Current `session-plan.schema.json` has only unique string `physical_cards`; it lacks selection-set ID/version, order contract, source, roles and validation provenance.
- Current `session-event.schema.json` has `CARD_RECOGNIZED` but no selection changed/submitted event and uses unconstrained payload.
- Current OpenAPI has a generic append-session-event command and no explicit CardSelectionSet resource.
- `POST /v1/card-combinations/resolve` has `maxItems=6`; this cannot settle OD-024.

Contract changes require a separate versioned compatibility task.

## 16. Owner Decisions

- `[OWNER DECISION REQUIRED] OD-023`: role grammar and whether physical-card order carries semantics.
- `[OWNER DECISION REQUIRED] OD-024`: maximum combination length by age.

The register attaches both decisions to `UC-LINK-001`, but they constrain the upstream selection contract. OD-024 is a blocking dependency discovered from the baseline even though the Phase 2 request names OD-023. Codex does not select a maximum.
