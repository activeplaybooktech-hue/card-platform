# CR-OCL-IMP-003 — Event Catalogue Classification

- Status: `OPEN_REQUIRES_EVENT_OWNER_DECISION`
- Priority: `P0_IMPLEMENTATION_BLOCKER`
- Owners: Architecture; Domain Event Owner; MOD-PACK; MOD-ENT; MOD-SAFETY; Security
- Requirement change: `NONE_REQUESTED`

## Gap

`Event_Matrix.csv` has 43 candidate rows, while `State_Transitions.csv` emits 35 additional names not present in the candidate catalogue. Not every state transition should automatically become an external event. Existing `PackActivated` already means physical claim/entitlement activation and cannot be reused for device atomic activation.

## Requested classification

For every candidate and transition signal, decide one of:

- versioned external domain event;
- internal aggregate transition signal;
- device-local event;
- telemetry-only observation;
- rejected alias.

`InstalledPackActivated` must remain distinct from the existing `PackActivated` unless a separately versioned decision changes the latter.

## Acceptance

Every producer, consumer, payload schema, privacy classification, ordering key and idempotency identity is explicit. No event implies ownership, entitlement, release approval or active local installation merely because bytes or an acknowledgement exist.
