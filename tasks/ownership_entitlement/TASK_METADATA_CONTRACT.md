# Implementation Task Metadata Contract

Every canonical task row must populate all fields below. A field may use `NOT_APPLICABLE_NON_UI` only when the task has no user/operator surface and the reason is recorded. Missing approved UI scope must use a Change Request, not a fabricated Screen/State ID.

| Field | Required content |
|---|---|
| Task ID | Stable `TASK-OE-*` identifier. |
| Capability ID | Exact `CAP-*` IDs from Ownership & Entitlement traceability. |
| Feature ID | `ENT-001`. |
| Use Case ID | `UC-ENT-001` plus exact `OE-SF-*` or control slice. |
| Business Rule ID | Exact IDs/ranges from `Business_Rules.csv`; external dependency rules may be added explicitly. |
| Screen ID | Approved `F-*`; `NOT_APPLICABLE_NON_UI`; or a Change Request blocker. |
| State ID | One or more of the 15 approved UI states, or `NOT_APPLICABLE_NON_UI`. |
| API ID | Exact `API-OE-*`; use `NOT_APPLICABLE` only with reason. |
| Error ID | Exact codes from the module Error Catalogue. |
| Event ID | Exact `EV-OE-*`; use `NOT_APPLICABLE_READ_ONLY` only for a side-effect-free task. |
| Entity/state transition | Named state machine and exact transition/transition set. |
| Gherkin scenario | Feature-file path plus exact scenario name; never a fictitious scenario. |
| Screenshot/golden baseline | Existing P0 PNG/manifest path plus `PENDING_HUMAN_REVIEW`, `NOT_APPLICABLE_NON_UI`, or Change Request blocker. |
| Security control | Exact `SEC-OE-*` IDs. |
| Definition of Ready | Task-specific prerequisites, approvals, contracts and data dependencies. |
| Definition of Done | Verifiable implementation, negative/recovery tests, evidence and trace update. |

## Status vocabulary

- `READY_FOR_IMPLEMENTATION`: all task inputs exist, but implementation has not started.
- `BLOCKED_RUNTIME_BOOTSTRAP`: target production runtime path/tooling is absent.
- `BLOCKED_CHANGE_REQUEST`: approved requirement/screen semantics are missing or inconsistent.
- `BLOCKED_RELEASE_COSIGN`: Product baseline exists but named release co-sign is outstanding.
- `PENDING_HUMAN_REVIEW`: deterministic visual candidate exists; human approval is absent.
- `DONE`: allowed only after the task-specific DoD and runtime evidence exist.

## Visual evidence rules

- P0 screen candidates are `F-018..F-023`, `F-025` and `F-045`.
- Candidate PNGs live under `design/screens/ownership-entitlement/<SCREEN_ID>/` and currently have `PENDING_HUMAN_REVIEW` status.
- Flutter implementation must render its own deterministic widget source; BA prototype PNGs are references, not implementation goldens.
- Golden acceptance requires a named human reviewer, review time and evidence.
- `O-028` and Phase-2 Family screens are not implementation-ready until their Change Requests provide canonical Screen Requirements, state matrices and visual gates.

## Change control

If implementation discovers a missing policy, contradictory state, new API meaning, new screen, new error outcome or new event semantic, the task stops at the affected boundary and creates/updates a Change Request. Implementation must not resolve the gap by editing the approved FRS or inferring a default.
