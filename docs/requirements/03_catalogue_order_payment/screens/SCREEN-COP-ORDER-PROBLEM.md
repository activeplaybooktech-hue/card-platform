# Functional Screen Requirement — SCREEN-COP-ORDER-PROBLEM Báo vấn đề đơn hàng

## 1. Identity and authority

| Field | Value |
|---|---|
| Screen ID | `SCREEN-COP-ORDER-PROBLEM` |
| Authority | `PROVISIONAL_PENDING_ODG_009`; not canonical |
| Module / use case / subflow | `MOD-CATALOG` / `UC-COM-001` / `COP-SF-013` |
| Plane / layer / actor | Commerce / Trust / authenticated adult |
| Delivery | Batch C evidence; must not be treated as catalogue approval |

## 2. Purpose

Allow an adult to report an actual issue on an own Order. Creating the case is inert: it changes no money, payment, fulfillment, OwnershipRight or Entitlement. This replaces legacy consumer refund-request moments without creating a refund flow.

## 3. Entry/exit

Entry only from authorized `F-017`. Exit to Order detail or provisional case status. Missing Order redirects safely; duplicate report opens the existing case.

## 4. Actions

Describe issue, select understandable category, optionally attach evidence, review and submit. Attachment permission is optional; denial never blocks a text-only report. Removing an attachment requires confirmation.

## 5. Trust copy

State before submit that the report opens a check only and has no immediate money/fulfillment/rights effect. Do not promise outcome, SLA, money return or entitlement change. Do not use an absolute statement denying legally mandatory remedies.

## 6. Authorization

Own Order, server-derived adult identity, purpose-bound evidence access, no cross-account enumeration. Submission needs idempotency, correlation and audit. Support may triage but not move money or rights.

## 7. Data read/write

Read minimal Order reference/category catalogue and existing-case status. Write minimal `OrderProblemCase OPEN` plus purpose-bound evidence reference only. Never store raw card/provider data, unnecessary address/contact or child data.

## 8. Business rules

`BR-REMEDY-001..004`, `BR-ORDER-001`, `BR-COM-OPS-002..003`, `BR-ETHICS-001..003`, approved `OD-012`.

## 9. Errors

`ORDER_PROBLEM_DUPLICATE` opens existing case; temporary/version issue is recoverable; `SERVICE_PERMISSION_DENIED` blocks safely; offline/session states preserve draft locally only in prototype and send nothing.

## 10. Telemetry

Safe category/state/submit outcome/correlation only. No free-text description, attachment content, personal data or sensitive evidence in telemetry.

## 11. Responsive

Form then trust explanation on mobile; two columns on desktop; textarea and controls reflow; large text no clipping; no evidence-only path.

## 12. Components

Breadcrumb, intro, category select, description textarea, optional attachment box, confirmation action, trust note, state shell, skeleton.

## 13. State matrix

| State | Applicability | Reason | Evidence |
|---|---|---|---|
| DEFAULT | APPLICABLE | Editable minimal report | RENDERABLE |
| LOADING | APPLICABLE | Order/category preparation asynchronous | RENDERABLE |
| EMPTY | APPLICABLE | No eligible own Order | RENDERABLE |
| SUCCESS | APPLICABLE | Case created with explicit unchanged effects | RENDERABLE |
| ERROR_RECOVERABLE | APPLICABLE | Temporary/version submit failure | RENDERABLE |
| ERROR_BLOCKING | APPLICABLE | Order/evidence trust failure | RENDERABLE |
| OFFLINE | APPLICABLE | Report not submitted offline | RENDERABLE |
| PERMISSION_REQUIRED | APPLICABLE | Optional attachment access | RENDERABLE |
| PERMISSION_DENIED | APPLICABLE | Continue text-only | RENDERABLE |
| SESSION_EXPIRED | APPLICABLE | Adult must re-authenticate before submit | RENDERABLE |
| READ_ONLY | APPLICABLE | Duplicate/existing case prevents resubmit | RENDERABLE |
| CONFIRMATION | APPLICABLE | Explicit inert-case confirmation | RENDERABLE |
| DESTRUCTIVE_CONFIRMATION | APPLICABLE | Remove draft attachment only | RENDERABLE |
| REDUCED_MOTION | APPLICABLE | Static accessible form | RENDERABLE |
| LARGE_TEXT | APPLICABLE | Form/trust text reflow | RENDERABLE |

## 14. Emotional and trust design

Desired: heard without being promised an outcome. Risk: believing a report immediately changes money or rights. Trust: explicit unchanged effects and clear verification path. One primary submit path, optional evidence, no blame/urgency, no refund framing, adult-only. Exit: adult knows the case was or was not sent.

## 15. Accessibility

Associated labels, understandable placeholder, optional evidence explanation, focus-visible, error summary, status announcement, target size, reduced motion and large-text coverage. Manual screen-reader/keyboard review pending.

## 16. Language gate

UI uses “báo vấn đề”, “yêu cầu kiểm tra”, “tiến trình xử lý”; no internal case/rule/state/API/decision term and no Refund label.

## 17. Prototype/evidence

Source `index.html?screen=SCREEN-COP-ORDER-PROBLEM`; 15 applicable × 2 viewports = 30 PNG. This evidence does not make the provisional ID canonical.

![Order Problem default mobile](../../../../design/screens/catalogue-order-payment/SCREEN-COP-ORDER-PROBLEM/SCREEN-COP-ORDER-PROBLEM__DEFAULT__390x844__v1.png)

## 18. Traceability

`UC-COM-001 → BR-REMEDY → provisional screen/state → prototype → PNG → order_problem_mandatory_remedy.feature/visual_batch_c.feature → TASK-COP-IMPLEMENTATION-PENDING`.

## 19. Blockers

Canonical catalogue ID, evidence privacy/retention and final Legal copy (`OD-COP-015`) remain pending. The prototype uses synthetic empty fields only.

## 20. Approval

`PENDING_HUMAN_REVIEW`; no baseline and no canonical approval inferred.
