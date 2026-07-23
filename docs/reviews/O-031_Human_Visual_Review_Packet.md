# O-031 — Human Visual Review Packet

## Review control

| Field | Value |
|---|---|
| Screen | `O-031 — Đối soát đơn và thanh toán` |
| Authority | `CANONICAL_APPROVED` screen ID; visual approval is human-only |
| Prototype | `prototypes/catalogue-order-payment/index.html?screen=O-031` |
| Render method | `STATIC_HTML_CHROME_HEADLESS` |
| Viewports | `1440x1024`; `1280x800` |
| Reviewable evidence | 13 states × 2 viewports = 26 PNG |
| Human visual status | `PENDING` |
| Expert pre-review | `REMEDIATION_COMPLETE_READY_FOR_HUMAN_REVIEW` |
| Baseline | `NOT_CREATED` |

This packet is a review aid. It does not approve the screen, fill a reviewer identity or create a visual baseline.

Phase 8 remediation now binds the action to selected record `Đối soát •••• 204`, identifies the duplicate-notification mismatch and states the exact zero-money proposal: `0 VND`, no accounting entry, no fulfillment or rights change, and no rewrite of original history. CONFIRMATION restates that operation before submission; SUCCESS shows safe proposal reference `•••• 842`, its unapplied effect and the next independent-review step. The affected rows are `READY_FOR_HUMAN_REVIEW_AFTER_REMEDIATION`; `human_result` remains untouched.

## State disposition

| State | Applicability | Evidence/result |
|---|---|---|
| DEFAULT | APPLICABLE | Two remediated PNG; selected record, mismatch and exact effect are visible |
| LOADING | APPLICABLE | Two PNG ready for human review |
| EMPTY | APPLICABLE | Two PNG ready for human review |
| SUCCESS | APPLICABLE | Two remediated PNG; safe reference, unapplied effect and next step are visible |
| ERROR_RECOVERABLE | APPLICABLE | Two PNG ready for human review |
| ERROR_BLOCKING | APPLICABLE | Two PNG ready for human review |
| OFFLINE | APPLICABLE | Two PNG ready for human review |
| PERMISSION_REQUIRED | NOT APPLICABLE | No device permission is used |
| PERMISSION_DENIED | APPLICABLE | Two PNG ready for human review |
| SESSION_EXPIRED | APPLICABLE | Two PNG ready for human review |
| READ_ONLY | APPLICABLE | Two PNG ready for human review |
| CONFIRMATION | APPLICABLE | Two remediated PNG; exact selected operation is restated before proposal submission |
| DESTRUCTIVE_CONFIRMATION | APPLICABLE | `RENDER_BLOCKED_RELEASE_AUTHORITY`; final application is outside the approved documentation scope |
| REDUCED_MOTION | APPLICABLE | Two PNG ready for human review |
| LARGE_TEXT | APPLICABLE | Two PNG ready for human review |

## Human review instructions

Review every row in `docs/reviews/O-031_Human_Visual_Review_Checklist.csv` against the runnable source, then complete these gates:

1. **Outcome and next step:** copy makes clear whether the record is read-only, under review, proposed, blocked or safely recorded; it never says a payment/correction is complete when it is not.
2. **Unchanged facts:** original transaction and Order history are visibly preserved; proposal acknowledgement does not imply money or rights changed.
3. **Authorization:** the UI does not claim to be the authorization boundary; denial/session/offline states stop safely and leak no cross-account/provider detail.
4. **Language:** visible and accessibility text is plain Vietnamese and contains no internal state/role/API/backend/payload/telemetry/decision markers.
5. **Privacy:** references are masked; no PAN/CVV, provider secret/raw payload, full address, ChildProfile or unnecessary identity appears.
6. **Accessibility:** keyboard order and visible focus; semantic table/landmarks; screen-reader announcements; minimum target size; contrast; 200% zoom; large-text reflow; reduced motion.
7. **Trust and ethics:** no fake urgency, pressure, invented amount/provider, silent correction, voluntary-refund wording or child-directed commerce.
8. **Responsive comparison:** no clipping, collision, hidden action or misleading hierarchy at either viewport.

## Decision form — human use only

| Field | Human entry |
|---|---|
| Reviewer name and role |  |
| Review date/timezone |  |
| Result | `PENDING / APPROVE / REJECT` |
| Rejected state/file references |  |
| Accessibility evidence reference |  |
| Trust/privacy evidence reference |  |
| Approved baseline reference |  |

Approval is invalid if any checklist row is blank, a blocked state is treated as approved, or the reviewer is not a named human with the required authority.

## Adjustment boundary

This packet covers O-031 only. It does not review or promote `SCREEN-COP-OP-ADJUSTMENT`, which remains `PROVISIONAL_PENDING_ODG_009`; its `SUCCESS`, `CONFIRMATION` and `DESTRUCTIVE_CONFIRMATION` states remain blocked.
