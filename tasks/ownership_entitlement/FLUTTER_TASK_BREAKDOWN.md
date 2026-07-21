# Flutter Task Breakdown

Target after runtime bootstrap: `apps/family_mobile`. Only the eight approved P0 screens may be implemented without a new Change Request.

| Task ID | Slice | Approved screen/state scope | Gate |
|---|---|---|---|
| `TASK-OE-FLT-001` | Typed client and command-state foundation | Non-visual client support for safe idempotency/correlation, in-flight unknown outcome and secret redaction | OpenAPI freeze; runtime bootstrap |
| `TASK-OE-FLT-002` | Pack activation journey | `F-018..F-023`; 40 applicable screen/state combinations represented by 160 candidate PNGs | Backend activation/dispute; camera permission; human visual approval before golden acceptance |
| `TASK-OE-FLT-003` | Ownership Center and detail | `F-045;F-025`; 19 applicable screen/state combinations represented by 76 candidate PNGs | Ownership/resolver APIs; backend auth; human visual approval |
| `TASK-OE-FLT-004` | Offline artifact engine and reconnect | Signature/expiry/version verification and reconnect recovery; no new Phase-2 screen | Offline service/key contract; `CR-OE-IMP-003` for any new UI |
| `TASK-OE-FLT-005` | Accessibility, copy and visual acceptance | All eight P0 screens; large text, reduced motion, focus/labels/touch targets and deterministic Flutter renders | Named human reviewer required before accepting goldens |

## P0 visual source map

- Screen Requirements: `docs/requirements/02_ownership_entitlement/screens/`.
- BA prototype: `prototypes/ownership-entitlement/lib/main.dart`.
- Candidate manifests/PNGs: `design/screens/ownership-entitlement/<SCREEN_ID>/`.
- Acceptance: `tests/acceptance/02_ownership_entitlement/ui/UC-ENT-001_ownership_entitlement_visual.feature`.
- Current status: `236` PNGs exist; human visual approval remains `PENDING`.

## Flutter hard rules

- The private activation secret must not enter navigation URLs, analytics, crash reports, screenshots, clipboard history or persisted form-state beyond approved secure handling.
- Losing network after submit is an unknown outcome until status/retry reconciles the same intent; UI must not promise that no right changed.
- UI never selects claimant identity or decides authorization.
- `OFFLINE` does not authorize mutation; it provides safe stop/retry or verifies a previously issued signed artifact.
- Copy must pass the user-facing language gate and explain what happened, what to do next and what did or did not change.
- Phase-2 Family screens remain blocked by `CR-OE-IMP-003`.
