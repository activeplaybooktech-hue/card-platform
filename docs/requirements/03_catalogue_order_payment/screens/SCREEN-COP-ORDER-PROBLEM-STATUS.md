# Functional Screen Requirement — SCREEN-COP-ORDER-PROBLEM-STATUS Tiến trình vấn đề đơn hàng

## 1. Identity and authority

| Field | Value |
|---|---|
| Screen ID | `SCREEN-COP-ORDER-PROBLEM-STATUS` |
| Authority | `PROVISIONAL_PENDING_ODG_009`; not canonical |
| Module / use case / subflow | `MOD-CATALOG` / `UC-COM-001` / `COP-SF-013` |
| Plane / layer / actor | Commerce / Trust / authenticated adult |
| Delivery | Batch C partial Owner-blocked; human review pending |

## 2. Purpose

Show the progress of an inert Order problem and explain the verified, independently approved, audited path for any mandatory remedy. It is not Refund Status and must not expose a self-service money-return action.

## 3. Entry/exit

Entry from case-created success, duplicate-case recovery or own Order. Exit to Order detail; optional additional information remains part of the same case.

## 4. Actions

View progress, refresh, send additional information after confirmation, return to Order. No accept-money, choose-remedy, refund, direct entitlement or operator approval control.

## 5. Trust copy

Use three steps: recorded, verifying evidence, no conclusion yet. Do not invent SLA/outcome. State that only verified evidence, exact effect and a different authorized confirmer can lead to a mandatory action. Reporting remains unchanged until then.

## 6. Authorization

Own case/Order projection only; server-derived identity; sensitive evidence masked. Support triages only. Proposer cannot approve own adjustment; allowlisted workflow applies exact approved effect with durable audit.

## 7. Data read/write

Read safe case status, last update category, verification/approval projection. Additional information appends to same case. No raw provider evidence, financial payload, full audit record or unrelated rights. No consumer money command.

## 8. Business rules

`BR-REMEDY-001..004`, `BR-COM-OPS-002..003`, `BR-RECON-002`, `OE-ODG-017`, `OE-ODG-020`, `OD-012`.

## 9. Error mapping

`ORDER_PROBLEM_NOT_FOUND`, `MANDATORY_REMEDY_SOURCE_UNVERIFIED`, `MANDATORY_REMEDY_STATE_CONFLICT`, `MANUAL_ADJUSTMENT_APPROVAL_REQUIRED`, `AUDIT_WRITE_FAILED`, `SERVICE_PERMISSION_DENIED`. Customer surface maps these to safe progress/retry/blocking copy without exposing internal evidence.

## 10. Telemetry/audit

Safe view/status/refresh/add-info outcome/correlation. Any future exact effect needs source evidence, separate proposer/approver, idempotency and audit. No sensitive case content in telemetry.

## 11. Responsive

Ordered steps then summary on mobile; two columns desktop; large text reflows; current/done status uses text and shape, not color only.

## 12. Components

Breadcrumb, intro, ordered progress list, current/done markers, mandatory-action explanation, add-info/return controls, state shell, skeleton.

## 13. State matrix

| State | Applicability | Reason | Evidence |
|---|---|---|---|
| DEFAULT | APPLICABLE | Open case under evidence review | RENDERABLE |
| LOADING | APPLICABLE | Status read asynchronous | RENDERABLE |
| EMPTY | APPLICABLE | No own case to follow | RENDERABLE |
| SUCCESS | APPLICABLE | Exact mandatory outcome is a required final state | RENDER_BLOCKED_OWNER_DECISION |
| ERROR_RECOVERABLE | APPLICABLE | Version/status changed | RENDERABLE |
| ERROR_BLOCKING | APPLICABLE | Inaccessible/untrusted case | RENDERABLE |
| OFFLINE | APPLICABLE | No inferred outcome offline | RENDERABLE |
| PERMISSION_REQUIRED | NOT APPLICABLE | Evidence permission belongs to form | N/A |
| PERMISSION_DENIED | NOT APPLICABLE | Evidence denial belongs to form | N/A |
| SESSION_EXPIRED | APPLICABLE | Adult re-authentication required | RENDERABLE |
| READ_ONLY | APPLICABLE | Case progress is normally read-only | RENDERABLE |
| CONFIRMATION | APPLICABLE | Confirm append of additional information | RENDERABLE |
| DESTRUCTIVE_CONFIRMATION | NOT APPLICABLE | Consumer cannot delete case/outcome | N/A |
| REDUCED_MOTION | APPLICABLE | Static progress variant | RENDERABLE |
| LARGE_TEXT | APPLICABLE | Steps/summary reflow | RENDERABLE |

## 14. Emotional and trust design

Desired: patiently informed, not abandoned or falsely reassured. Risk: mistaking case creation for an approved remedy. Trust: explicit evidence/independent-confirmation gates and no invented time/outcome. One optional add-info action, no pressure or money promise, adult-only. Exit: adult knows what is being checked and what remains unchanged.

## 15. Accessibility

Ordered semantic progress, current step text, visible focus, descriptive controls, live status where appropriate, reduced motion, large text, no color-only meaning. Manual assistive review pending.

## 16. Language gate

UI avoids `MandatoryRemedyAdjustment`, audit/API/state/role terminology and every Refund label. Plain explanation replaces internal workflow names.

## 17. Prototype/evidence

Source `index.html?screen=SCREEN-COP-ORDER-PROBLEM-STATUS`; 11 renderable × 2 = 22 PNG. `SUCCESS` has no PNG until exact effect and Legal copy are approved.

![Order Problem Status default mobile](../../../../design/screens/catalogue-order-payment/SCREEN-COP-ORDER-PROBLEM-STATUS/SCREEN-COP-ORDER-PROBLEM-STATUS__DEFAULT__390x844__v1.png)

## 18. Traceability

`UC-COM-001 → BR-REMEDY/BR-COM-OPS → provisional status/state → prototype → PNG/blocker → order_problem_mandatory_remedy.feature/visual_batch_c.feature → TASK-COP-IMPLEMENTATION-PENDING`.

## 19. Blockers

Exact mandatory-remedy matrix/effect, Legal customer wording, canonical Screen ID and operator handoff remain Owner Decisions. Therefore `SUCCESS` is fail-closed and unrendered.

## 20. Approval

`PENDING_HUMAN_REVIEW`; source/automated checks are not approval and no baseline may be created.
