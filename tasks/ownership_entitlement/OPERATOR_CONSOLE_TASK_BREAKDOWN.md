# Operator Console Task Breakdown

Target after runtime bootstrap: `apps/operator_console`. No Operator UI in this module is implementation-ready because `O-028` has no canonical Screen Requirement, state matrix, prototype or human-reviewed visual package.

| Task ID | Intended slice | Current screen evidence | Status |
|---|---|---|---|
| `TASK-OE-OPS-001` | Assigned claim-dispute triage with masked requester/pack/evidence projection and purpose-bound audit | `O-028` appears in traceability only | `BLOCKED_CHANGE_REQUEST: CR-OE-IMP-002` |
| `TASK-OE-OPS-002` | Support Adjustment proposal/review queues and masked remedy/recall context with proposer/approver separation | No approved screen/state catalogue in the module | `BLOCKED_CHANGE_REQUEST: CR-OE-IMP-002` |

## Work allowed before Change Request approval

- Confirm backend projection fields and deny rules.
- Define non-visual API, RLS, audit, SoD and contract tests.
- Inventory operator roles and case-purpose binding.
- Prepare a screen-plan gate without creating UI source, state IDs, prototype, screenshots or goldens.

## Hard gates after Change Request approval

- Canonical Screen ID and all 15 state applicability rows.
- Functional Screen Requirement, Trust Layer design, deterministic fixture and responsive web viewports.
- Keyboard/focus/screen-reader/error/permission/session-expired acceptance.
- Claimant/ChildProfile/payment/secret field-level privacy review.
- Human visual approval before visual-regression baseline.
- Backend authorization and RLS remain the enforcement points; hidden controls are not authorization.
