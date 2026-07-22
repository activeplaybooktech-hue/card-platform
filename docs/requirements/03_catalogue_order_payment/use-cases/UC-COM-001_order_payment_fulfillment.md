# UC-COM-001 — Cart, quote, order, payment and fulfillment

## 1. Metadata

- Capability: `CAP-05`
- Feature: `COM-001`
- Module owner: `MOD-CATALOG`
- Priority: `P0`
- Status: `DRAFT_FOR_OWNER_REVIEW`
- Subflows: `COP-SF-003..014`

## 2. Actors

- Primary: authenticated adult buyer/`R-OWNER`.
- Secondary: payment adapter/provider, fulfillment adapter, MOD-ENT workflow, reconciliation workflow, authorized Product/Commerce/Finance/Support operators.
- Prohibited: ChildProfile, Child Play and AI Agent as buyer, approver or money/rights mutator.

## 3. Goal

Convert an eligible Offer into an auditable Order whose server-calculated price, verified payment, independent fulfillment and downstream rights effects remain distinct and recoverable.

## 4. Trigger

An adult adds an eligible Offer to Cart, confirms a valid Quote, resumes Checkout, receives a provider event, or an authorized workflow reconciles/fulfills an existing Order.

## 5. Preconditions

- Checkout actor is an authenticated adult.
- Product/Offer/PriceBook versions are active.
- Quote is valid and server-authoritative.
- Required Owner Decisions are approved for any provider/method/tax/shipping behavior exposed in production.

## 6. Success postconditions

- Order has an immutable accepted pricing/terms snapshot.
- At most one payable balance is accepted as successful unless a separately approved split/partial policy exists.
- Fulfillment requests and verified facts are idempotent and observable.
- MOD-ENT receives only verified versioned source facts/commands and applies its own rules.

## 7. Minimum guarantee on failure

- No duplicate Order, charge, fulfillment or rights grant.
- No client/redirect value becomes financial truth.
- Existing verified payment/history is not deleted.
- Unknown outcome remains observable and blocks unsafe retry.

## 8. Scope and out of scope

In scope: Cart, Quote, Checkout, Order, payment attempts, provider verification, fulfillment requests, subscription billing, gift, chargeback, reconciliation, Order problems and mandatory remedies. Out of scope: voluntary/self-service refund, ownership policy, pack activation, provider installation, production API/schema/RLS.

## 9. Main flow

1. Adult creates/updates Cart without creating rights or reservation.
2. Server evaluates eligibility and creates versioned Quote.
3. Adult confirms current Quote, authorized Household target if required, delivery and terms.
4. Server idempotently creates Order and consumes Quote atomically.
5. Server creates PaymentIntent and one PaymentAttempt through an approved adapter.
6. Client may return from provider but reads server status only.
7. Backend accepts payment only after verified webhook/provider query/reconciliation matches exact intent tuple.
8. Order becomes PAID and creates idempotent digital/physical FulfillmentRequests.
9. Authenticated fulfillment facts progress each request independently.
10. Verified fulfillment is sent to MOD-ENT for ownership/entitlement provisioning according to approved Ownership baseline.

## 10. Alternative flows

- Multiple failed/expired attempts precede one verified success.
- Client closes/reopens while attempt is pending/unknown.
- Digital fulfillment completes before physical fulfillment.
- Gift uses minimum adult recipient contact and a separate claim workflow.
- Subscription renewal uses the same verified payment controls.

## 11. Exception flows

- Quote changed/expired: create replacement and require reconfirmation.
- Invalid/duplicate/out-of-order webhook: reject or return stable idempotent outcome.
- Amount/currency mismatch: no paid state; create reconciliation case.
- Verified payment but Order projection update fails: workflow/outbox retries without new charge.
- Stock unavailable after payment: keep payment history and open OrderProblemCase.
- Chargeback: review affected source only.
- Mandatory legal/commercial correction: verified source and independent approval only.

## 12. Business Rules

All `BR-PRICE`, `BR-CART`, `BR-CHECKOUT`, `BR-ORDER`, `BR-PAY`, `BR-FUL`, `BR-SUB-BILL`, `BR-GIFT`, `BR-DISPUTE`, `BR-RECON`, `BR-REMEDY`, `BR-COM-OPS` and `BR-ETHICS` rules in the module catalogue.

## 13. Field validation

- Opaque IDs, expected versions and bounded enum values.
- Client amount/currency/discount/tax/shipping values are not authoritative.
- Address/contact fields are purpose-bound and validated without account enumeration.
- Provider event body/size/schema validated before domain processing.

## 14. Authorization and recent auth

Server derives the adult buyer. Every Order/Cart/case read is resource-scoped. Payment method, billing change, sensitive correction and operator actions use purpose-bound recent auth. Support is masked/read/propose only. Money/rights effects require allowlisted service and separation of duties.

## 15. Privacy

No PAN/CVV/provider secret. No ChildProfile data. Gift purchaser cannot see recipient Household. Address/invoice/payment evidence is minimized, masked and retained only under approved policy.

## 16. Audit

Every command and state transition records actor/service, purpose, source, expected/resulting version, idempotency, correlation and safe reason. Sensitive adjustments record distinct proposer/approver.

## 17. UI screens and states

- Existing canonical screens: `F-014`, `F-015`, `F-016`, `F-017`, `F-047`, `O-031`.
- Additional flow moments remain descriptive/provisional until screen catalogue approval.
- Visual Batch B evaluates exactly 15 states for each of `F-014`, `F-015` and `F-016`; 34 renderable states have deterministic evidence at two viewports.
- `F-015/SUCCESS` and `F-015/CONFIRMATION` remain `RENDER_BLOCKED_OWNER_DECISION`; no final price, terms or Order-created UI is fabricated.
- All rendered Batch B evidence remains `PENDING_HUMAN_REVIEW` and is not a visual baseline.
- Visual Batch C evaluates 60 state rows across `F-017`, `F-047` and two provisional Order Problem surfaces; 49 renderable states have 98 PNG and three Owner-blocked states have none.
- Order Problem creation is inert. The provisional status surface explains verified source, exact effect, independent approval and audit for Mandatory Remedy without exposing a refund flow or promising an outcome.
- `SCREEN-COP-ORDER-PROBLEM*` visual evidence does not approve canonical Screen IDs.
- No Refund Eligibility, Refund Request, Refund Status, Refund Queue or Refund Review screen exists.
- Order Problem and Mandatory Remedy replace those moments as controlled non-refund flows.

## 18. Data read/write

Writes Cart, Quote, Order, PaymentIntent/Attempt/Receipt, FulfillmentRequest, billing/gift/dispute/reconciliation/problem/adjustment references and audit/outbox. Does not write PersonAccount, Household, OwnershipRight or Entitlement.

## 19. Transaction boundary

- Quote calculation is one immutable snapshot operation.
- Order creation atomically consumes one Quote and writes Order/history/idempotency/outbox.
- Webhook receipt is durably recorded before/with normalized processing.
- Each domain transition commits its own aggregate, audit and outbox; cross-module workflows are retryable rather than distributed dual writes.

## 20. Idempotency

Required for every POST/DELETE command, provider event, fulfillment request/fact, reconciliation resolution and mandatory remedy/correction. Same key+payload returns original outcome; same key+different payload conflicts.

## 21. Concurrency

Expected versions, deterministic lock order and unique provider event/transaction/request keys prevent stale transition, duplicate capture and duplicate fulfillment. Out-of-order events cannot regress a stronger verified state.

## 22. API mapping

`API-COP-005..038`. All are documentation gaps/proposals except the limited/incompatible OpenAPI 1.1 Order and provider-named webhook baselines.

## 23. Event mapping

`EVT-COP-006..032`. Every event remains candidate until a separately authorized versioned schema/contract task.

## 24. Error and recovery

Mapped in `Error_Catalogue.csv`. Critical recoveries include re-quote, safe payment status check, reconciliation, idempotent fulfillment retry, OrderProblemCase and verified mandatory remedy.

## 25. Telemetry

Allowed: safe funnel/state transitions, retry reason category, latency and correlation. Critical payment/rights/audit facts are not sampled away. Prohibited: PAN/CVV, provider secrets/raw payload, full address/contact, child data and private evidence.

## 26. NFR

At-least-once safe, retryable, observable, provider-neutral, accessible, cross-account isolated and deterministic in tests. Numerical performance/SLA remains Owner/SRE decision.

## 27. Gherkin acceptance

Covered by all feature files under `tests/acceptance/catalogue_order_payment/`, especially payment, webhook, fulfillment, security, ethical commerce and Order problem/mandatory remedy.

## 28. Negative security

- Client amount/buyer/Household/provider success injection fails.
- Invalid/replayed/mismatched webhook has no financial/fulfillment effect.
- Cross-account Order and recipient data access is denied without enumeration.
- Support cannot apply own proposal; Agent cannot approve/publish/move money/grant rights.
- Excluded voluntary-refund commands are unavailable.

## 29. Dependencies

Identity adult server context, security policy, approved provider/shipping adapters, MOD-ENT verified source contract, audit/outbox, Legal/Finance decisions and Active Playbook.

## 30. Owner Decisions

`OD-010`, `OD-011`, `OD-013`, `OD-COP-001..019`; approved `OD-012`; approved Ownership decisions `OE-ODG-001`, `OE-ODG-015..020`.

## 31. Traceability

`UC-COM-001 → module rules → state/API/event/error matrices → F-014/F-015/F-016/F-017/F-047/O-031 → acceptance features → Catalogue_Order_Payment_Traceability.csv`.

## 32. Definition of Ready

- Provider/tax/shipping behaviors needed by implementation are decided.
- Contract compatibility and threat review pass.
- No voluntary-refund endpoint/state/event/UI is present.

## 33. Definition of Done

- All happy/alternative/negative/security/concurrency cases pass.
- Verified payment and fulfillment are separate and idempotent.
- Rights changes occur only in MOD-ENT from verified source.
- Mandatory remedies and chargebacks are independently approved and auditable.

## 34. Implementation task boundary

Future placeholder: `TASK-COP-IMPLEMENTATION-PENDING`. Production code, contract, migration, RLS, provider and infrastructure are not authorized here.

## 35. Approval boundary

Documentation does not select provider, publish offer/price, approve money movement, approve ownership effect, approve visual baseline or provide legal sign-off.
