# Ownership & Entitlement Change Request Register

This register records requirement gaps found while planning. Creating a Change Request does not approve its proposed resolution.

| Change Request | Gap | Affected implementation | Current gate |
|---|---|---|---|
| `CR-OE-IMP-001` | FRS excludes Subscription state `REFUNDED`, while Data Impact and two transition replay descriptions still use it. | Subscription schema, transition code, event payload, migration and tests | `OPEN_REVIEW_REQUIRED`; implementation must use no `REFUNDED` state until resolved |
| `CR-OE-IMP-002` | `O-028` is referenced by traceability, but no canonical Operator Screen Requirement/state/prototype/golden package exists. | Claim dispute, Support Adjustment, recall/remedy Operator UI | `OPEN_REVIEW_REQUIRED`; Operator UI tasks blocked |
| `CR-OE-IMP-003` | Subscription, Gift, Transfer, Offline License, Remedy, Recall and Support Family UI remains deferred without canonical Screen IDs/requirements. | Phase-2 Flutter UI | `OPEN_REVIEW_REQUIRED`; no Phase-2 screen implementation |

No Product Owner P0 decision is open in the approved module baseline. These requests govern consistency and missing implementation/UI scope; they do not reopen unrelated approved behavior automatically.
