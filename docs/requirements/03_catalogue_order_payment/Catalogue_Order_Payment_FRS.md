# Functional Requirement Specification — Catalogue, Order & Payment

## 0. Document control

| Field | Value |
|---|---|
| Requirement ID | `FRS-COP-1.0` |
| Capabilities | `CAP-01`; `CAP-05` |
| Features | `CAT-001`; `COM-001` |
| Canonical Use Cases | `UC-CAT-001`; `UC-COM-001` |
| Owning module | `MOD-CATALOG` (programme alias covering Catalogue and Commerce) |
| Dependencies | `MOD-IAM`; `MOD-ENT`; `MOD-AUDIT`; fulfillment providers through adapters |
| Status | `DRAFT_FOR_OWNER_REVIEW` |
| Documentation scope | BA, UX, acceptance and traceability only |
| Production implementation | `NOT_AUTHORIZED` |
| Product decision source | `OWNERSHIP_ENTITLEMENT_22_DECISIONS_RECORD_2026-07-21.md` |

This FRS is testable documentation. It does not approve a payment provider, tax model, shipping provider, production API, database schema, RLS policy or runtime implementation.

## 1. Executive outcome

The module must preserve the following evidence chain:

`Product/Offer → Cart → Server-authoritative Quote → Checkout → Order → Payment Attempt (1..n) → Verified Payment → Fulfillment Request → Verified Fulfillment → Ownership/Entitlement Provisioning`

The following meanings are locked:

1. A Cart is an editable shopping intention. It creates no ownership, entitlement, fulfillment promise or payment fact.
2. An Order is a commercial record created from a valid server quote. It does not mean payment succeeded.
3. A Payment return URL from the provider is navigation evidence only. It is never payment proof.
4. Payment becomes verified only through authenticated backend/provider verification or trusted reconciliation.
5. A webhook must pass provider-adapter signature, timestamp and replay validation and must be processed idempotently.
6. The client never determines the final amount, currency, discount, tax or shipping fee.
7. The server stores the accepted quote and immutable pricing snapshot on the Order.
8. One Order may have multiple PaymentAttempts; successful capture is guarded against duplication.
9. Digital and physical fulfillment have independent but correlated states.
10. Payment success never writes an Entitlement or OwnershipRight directly.
11. Child Play Mode has no catalogue, price, paywall, purchase prompt or commerce telemetry.
12. The platform never stores raw PAN, CVV or equivalent payment-card authentication data.
13. Chargeback and mandatory correction/remedy use controlled, auditable workflows with separation of duties.
14. No payment provider is selected until an authorized Owner Decision closes `OD-010` and contract compatibility review passes.

## 2. Approved no-voluntary-refund boundary

Consumer v1 has no voluntary/change-of-mind refund, no self-service refund request, no refund eligibility journey and no refund queue. A completed purchase is intended for use.

This boundary does not remove mandatory remedies for duplicate or incorrect charging, non-fulfillment, seller fault, non-conformity, safety recall, fraud correction or applicable legal duties. Such cases are modeled as `OrderProblemCase` followed, only when verified, by a controlled `MandatoryRemedyAdjustment` or `PaymentCorrection`. Chargeback remains an external payment dispute process rather than a refund feature.

No customer-facing surface may say “không hoàn tiền trong mọi trường hợp”. Final pre-purchase terms and remedy wording remain `[OWNER DECISION REQUIRED]` and require Legal review.

The following are explicitly absent from this FRS:

- `RefundRequest` and `Refund` entities;
- refund state machine and refund-related Order states;
- public or authenticated consumer refund endpoint;
- refund CTA, eligibility screen, status screen or operator refund queue;
- `RefundRequested`, `RefundApproved`, `RefundSucceeded` and `RefundFailed` events;
- voluntary-refund-driven ownership or entitlement mutation.

## 3. Source of truth and precedence

1. This FRS after Product Owner approval.
2. Approved Identity & Household and Ownership & Entitlement requirements.
3. Approved Business Rules, Owner Decisions and ADRs.
4. Versioned OpenAPI/event/data contracts. Existing payment paths are compatibility baseline, not provider approval.
5. Security, privacy and data-retention controls.
6. Active Playbook Calm Wonder design standard, tokens and supplied brand assets.
7. Prototype source, deterministic renders and human-approved visual baseline.

When a legacy source mentions voluntary refund, the approved 2026-07-21 Product Owner decision and this FRS take precedence for consumer v1. Legacy sources outside this task remain compatibility debt and are not silently rewritten.

## 4. Actors and authorization principals

| Actor | Allowed purpose | Hard boundary |
|---|---|---|
| `ADULT_PUBLIC` | Read released public catalogue and public offer disclosures | Cannot checkout, create Order or access private ownership data |
| `ADULT_AUTHENTICATED` / `R-OWNER` | Manage own Cart, Quote, Order and billing; select an eligible Household target | Server derives PersonAccount; resource ownership checked on every request |
| `R-COADMIN` / `R-CAREGIVER` | Read public catalogue; other commerce powers require explicit permission | No purchase or billing authority from Household membership alone |
| `R-SUPPORT` | Read masked Order/payment/fulfillment projections and triage OrderProblemCase | Cannot verify own proposal, move money or alter OwnershipRight directly |
| Finance/Commerce operator | Reconciliation and verified correction under assigned permissions | Sensitive adjustment requires independent approval |
| Product/Commerce operator | Draft and propose Product/Offer/PriceBook changes | Cannot self-publish without required review gate |
| Payment provider adapter | Submit signed provider facts | Provider payload is untrusted until verified and normalized |
| Fulfillment adapter | Submit authenticated fulfillment facts | Cannot grant ownership or entitlement directly |
| `ChildProfile` / Child Play | None | Never an auth principal; no commerce surface or event |
| AI Agent | Documentation/automation only | Cannot approve product, price, payment, remedy or release |

Backend authorization is mandatory. Hiding a control on the client is not authorization.

## 5. Module boundary

### 5.1 Owned or proposed concepts

- Product, ProductVersion, ProductVariant and SKU reference.
- Offer, PriceBook, Price, Promotion and availability projection.
- Cart, CartLine, PriceQuote and QuoteLine.
- CheckoutSession reference.
- Order, OrderLine and OrderStatusHistory.
- PaymentIntent, PaymentAttempt and PaymentTransactionReference.
- PaymentWebhookReceipt.
- Digital and Physical FulfillmentRequest; ShipmentSummaryReference.
- BillingSchedule/BillingAttempt projection.
- GiftOrder reference.
- Chargeback/Dispute and ReconciliationRecord.
- OrderProblemCase and verified MandatoryRemedy/PaymentCorrection reference.
- Receipt/Invoice reference.
- IdempotencyRecord, correlation reference and AuditRecord.

### 5.2 Explicitly not owned

- PersonAccount, Household, HouseholdMembership or ChildProfile.
- OwnershipRight, HouseholdAccessGrant, Entitlement or OfflineLicense.
- Private pack activation and public card identifiers.
- Card Master, physical manufacturing, safety recall authoring or release publication.
- Provider credentials, raw card data or provider-specific domain invariants.

Commerce emits a versioned, verified and idempotent fulfillment/source fact. `MOD-ENT` alone evaluates and applies ownership/entitlement effects.

## 6. Product model

The model must not hard-code one pack or topic. It must represent at least:

| Product type | Commercial composition | Required disclosure |
|---|---|---|
| `DIGITAL_DECK` | Digital owned core or subscription source, subject to offer | Owned versus subscribed access; compatible devices; fulfillment trigger |
| `PHYSICAL_PACK` | Physical item with separate activation/fulfillment semantics | Box contents; shipping; activation condition; digital rights, if any |
| `DIGITAL_PHYSICAL_COMBO` | Digital and physical lines in one Order | Independent fulfillment; exact owned/subscription portions |
| `FAMILY_SUBSCRIPTION` | Time-bound entitlement source | Price today; cycle; renewal; cancellation; owned core retained |
| `SCHOOL_LICENSE` | Future organization licence | `DEFERRED`; no consumer ownership inference |
| `GIFT_PRODUCT` | Purchase for an adult recipient | Minimal recipient contact; no ChildProfile creation or Household disclosure |
| `TRIAL_OFFER` | Time-bound entitlement source | Start/end condition; conversion terms only after Owner approval |
| `REPLACEMENT_ITEM` | Controlled support/mandatory-remedy artifact | Verified source case; no new payment by default |
| `SHIPPING_FEE` | Quote/Order charge line | Destination/method basis and final server amount |
| `PROMOTIONAL_BUNDLE` | Versioned offer composition | Components; stacking rule; effective window |

Every released Product/Offer must expose the product/offer version, availability window, audience/topic, device requirements, physical contents, owned rights, subscription rights, shipping applicability, activation condition, billing/renewal/cancellation disclosures and applicable mandatory-remedy/legal terms reference. Missing mandatory disclosure blocks purchase.

## 7. Functional subflows

| Subflow | Canonical Use Case | Outcome |
|---|---|---|
| `COP-SF-001` Catalogue discovery | `UC-CAT-001` | Public or adult sees released products without private data |
| `COP-SF-002` Product/offer rights | `UC-CAT-001` | User distinguishes owned, subscription and physical value |
| `COP-SF-003` Cart | `UC-COM-001` | Editable cart without ownership or reservation claim |
| `COP-SF-004` Quote | `UC-COM-001` | Versioned server total with expiry and component breakdown |
| `COP-SF-005` Checkout | `UC-COM-001` | Adult confirms identity, target, delivery, terms and current quote |
| `COP-SF-006` Order | `UC-COM-001` | Idempotent Order with immutable accepted pricing snapshot |
| `COP-SF-007` Payment | `UC-COM-001` | One or more attempts converge on a verified payment state |
| `COP-SF-008` Fulfillment | `UC-COM-001` | Digital/physical requests progress independently and observably |
| `COP-SF-009` Subscription billing | `UC-COM-001` | Verified billing facts feed subscription entitlement source |
| `COP-SF-010` Gift | `UC-COM-001` | Adult-to-adult gift with minimal recipient data |
| `COP-SF-011` Chargeback/dispute | `UC-COM-001` | Affected source reviewed without erasing unrelated owned core |
| `COP-SF-012` Reconciliation | `UC-COM-001` | Provider, Order and internal records converge through audited correction |
| `COP-SF-013` Order problem/mandatory remedy | `UC-COM-001` | Report is triaged; only verified outcome can move money or affect rights |
| `COP-SF-014` Operator commerce | `UC-COM-001` | Segregated catalogue and financial operations with audit |

## 8. Catalogue requirements

1. Guests and authenticated adults can list released, region/channel-eligible products without receiving private ownership details.
2. Filters support age band, topic and product type and must work across multiple topics.
3. Product detail distinguishes digital, physical, combo and subscription composition.
4. Availability may be `AVAILABLE`, `TEMPORARILY_UNAVAILABLE`, `OUT_OF_STOCK`, `REGION_RESTRICTED`, `DEVICE_INCOMPATIBLE` or `RETIRED` as a projection; unavailable products cannot enter a valid Quote.
5. Ownership badges come from an authorized ownership projection and are advisory for discovery. They cannot prove checkout authority.
6. “What you own” and “what you rent” must be separate, plain-language groups.
7. Public price/shipping disclosure is blocked at final copy/detail level by `OD-007`; prototypes use non-transactional placeholder disclosure and never invent prices.
8. Digital-only sale is blocked by `OD-008`; Product type support does not mean the offer is active.
9. Bundle pricing is blocked by `OD-009`; the server still represents a bundle as versioned lines.

## 9. Cart and quote requirements

1. Cart create/update/remove commands are idempotent and scoped to the adult or anonymous cart token approved in a later contract.
2. Adding an already-owned item returns an explicit advisory outcome; whether purchase is blocked depends on Product/Offer semantics.
3. Duplicate items, bundle overlap and promotion stacking are evaluated server-side.
4. Cart does not reserve stock under the current fail-safe baseline; `OD-011` remains open.
5. A Quote is created from current Cart contents and server context. It includes quote ID, version, expiry, currency, line amounts, discounts, tax status, shipping estimate/final fee status and total.
6. Client-submitted amount fields are ignored or rejected and never copied into the Order.
7. A stale Quote is not silently consumed. The server returns `PRICE_QUOTE_EXPIRED` or a superseding Quote requiring explicit confirmation.
8. Promotion, stock, shipping or price changes produce a new Quote version. They never change a paid Order.
9. Rounding uses the currency rule chosen by Finance; until then, implementation is blocked by an Owner Decision.

## 10. Checkout and Order requirements

1. Checkout requires an authenticated adult. Guest discovery does not imply guest checkout.
2. Recent authentication is required for payment-method changes, high-risk gift/order correction and other purposes defined by security policy.
3. Household target selection is allowed only among authorized targets returned by the server. The client cannot submit an arbitrary Household as authority.
4. Shipping address/method is required only when at least one line is physical.
5. Invoice fields are displayed only after `OD-013`/Legal/Finance decisions are approved.
6. Order review shows the price due today, renewal/cancellation facts when applicable, and independent digital/physical fulfillment expectations.
7. Order creation consumes one valid Quote version atomically and stores the immutable quote/pricing/terms snapshot.
8. Same idempotency key and same request returns the original outcome. Same key with different request returns a conflict.
9. An Order can be cancelled before payment. Cancellation after verified payment is not promised; it follows fulfillment or mandatory-remedy rules and remains owner-gated.
10. No Order state implies a voluntary refund path.

## 11. Payment requirements

1. PaymentIntent represents the amount/currency/order capture objective. PaymentAttempt represents one provider interaction.
2. Attempt number is unique within an Order/Intent and every attempt has an idempotency key, correlation ID and provider reference where available.
3. Hosted-payment/QR handoff is generated by the backend adapter. No provider secret is sent to the client.
4. Return handling displays only a server-read status. A “success” query parameter cannot mark an Order paid.
5. Provider events are verified before normalization. Invalid signature/timestamp is rejected and audited without fulfillment.
6. Duplicate provider event ID returns a stable idempotent acknowledgement and performs no duplicate side effect.
7. Out-of-order events are recorded and evaluated against current version/state; invalid regression does not overwrite a stronger verified fact.
8. Amount, currency, merchant/order reference and provider account must match the PaymentIntent before success is accepted.
9. A second successful capture for the same payable balance raises reconciliation/security handling instead of silently fulfilling twice.
10. Unknown outcomes remain `UNKNOWN`/pending reconciliation. UI must not encourage another payment until the server says retry is safe.
11. Verified payment and Order update use a recoverable outbox/workflow boundary so that a partial technical failure is observable and replayable.

## 12. Fulfillment and Ownership/Entitlement handoff

1. Verified payment may create digital and/or physical FulfillmentRequests based on immutable OrderLines.
2. Digital provisioning success is a verified fulfillment fact, not a direct entitlement write by Commerce.
3. Physical request progresses through allocation, shipment and delivery separately from digital fulfillment.
4. An Order may be partially fulfilled. Its projection must enumerate each line/request rather than hide the partial state.
5. Stock unavailable after payment becomes an OrderProblemCase and controlled fulfillment compensation/remedy path; payment is not deleted.
6. All fulfillment commands/events are idempotent and correlate Order, OrderLine and request IDs.
7. For account-bound D2C, verified payment may allow `MOD-ENT` to create a `PENDING` OwnershipRight; only verified fulfillment makes it `ACTIVE`, per `OE-ODG-001`.
8. Digital-only becomes active at verified digital fulfillment. Subscription is an entitlement source and never creates ownership.

## 13. Subscription billing

1. Billing schedule, start trigger, renewal retries, proration and cycle are policy-driven and remain blocked where Owner Decisions are open.
2. A renewal PaymentAttempt follows the same verification, idempotency and reconciliation controls as initial payment.
3. Failure progresses through configured retry/past-due/grace states; client copy must not invent dates.
4. Cancellation at period end must be easy to locate and must state the effective date.
5. Expiry removes only subscription-source capabilities. Independently owned core remains.
6. Reactivation before period end must be idempotent and version-checked.

## 14. Gift

1. Purchaser selects gift before Order creation and supplies only the minimum adult recipient contact approved by Privacy.
2. Gift flow never creates a ChildProfile and never exposes recipient Household data to the purchaser.
3. Paid gift creates a gift fulfillment/invitation reference; claim is owned by the approved gift/entitlement workflow.
4. Gift expiry and reissue follow `OE-ODG-015`; payment does not itself claim ownership for the recipient.

## 15. Order problem, mandatory remedy and payment correction

1. An adult may report an Order problem. The report creates no payment, fulfillment, ownership or entitlement mutation.
2. Duplicate reports return the existing case or a deterministic duplicate response.
3. Support triages a masked case and cannot approve its own proposed financial or ownership-impacting outcome.
4. Only an allowlisted Commerce/Legal/reconciliation workflow may record a verified MandatoryRemedyAdjustment or PaymentCorrection.
5. Every adjustment identifies verified source, reason category, affected lines/amount, approvers, accounting reference, idempotency key and correlation ID.
6. Entitlement effects, if legally approved, are exact source-scoped commands/events to `MOD-ENT`; unrelated owned core is preserved.
7. Mandatory monetary return is an exception outcome, not a consumer refund feature or promise.

## 16. Chargeback and dispute

1. Provider notification opens a Dispute only after signature/source verification.
2. The affected source may be suspended while conflicting mutations are blocked; unrelated sources and user data remain.
3. Evidence submission, appeal window and final decision follow `OE-ODG-018` and provider/legal rules.
4. A verified merchant outcome or customer outcome is applied through independently approved, append-only adjustments.
5. Chargeback never deletes Order, payment, fulfillment, ownership or audit history.

## 17. Reconciliation

1. Reconciliation is mandatory for payment attempts, captures, reversals/corrections, Orders and provider settlement references.
2. Match and mismatch results are recorded with source snapshot/hash, run ID and time window.
3. Mismatches create an auditable queue/incident. There is no silent data rewrite.
4. Reconciliation can supply trusted verification evidence only through an allowlisted workflow and exact source matching.
5. Manual money adjustment follows the Phase 7 Product baseline: every non-zero money effect and every accounting, fulfillment or rights-impacting effect requires a different Finance Approver, purpose-bound recent authentication and an allowlisted exact proposal. Finance/Security release co-sign and formal contract approval remain required before runtime use.

## 18. State model summary

Detailed transitions are in `State_Transitions.csv`. The Order state set is:

- Main: `DRAFT → PENDING_PAYMENT → PAYMENT_PROCESSING → PAID → PARTIALLY_FULFILLED → FULFILLED`.
- Terminal/exception: `EXPIRED`, `CANCELLED`, `FAILED`, `DISPUTED` as guarded outcomes/projections.
- No refund-related Order state exists.

Payment and fulfillment state machines are independent. `FULFILLED` never transitions backward to `PAID`; a later correction is represented by a linked adjustment and history entry.

## 19. Data, privacy and retention

1. Stable identifiers are opaque and server-generated.
2. Financial snapshots and state history are append-only or correction-linked; released Product/Offer versions are never updated in place.
3. Raw provider payload retention requires Security/Privacy/Finance approval and must be encrypted, access-controlled and redacted from normal logs.
4. PAN/CVV, provider secrets, activation secrets, raw identity proof and unnecessary recipient/child data are prohibited.
5. Address, recipient contact and invoice data use purpose limitation, access logging and policy-based retention.
6. Prototypes/tests use synthetic deterministic data only.

## 20. Errors and recovery

The canonical module proposal is `Error_Catalogue.csv`. Recovery rules include:

- stale price/quote: show changed facts and ask adult to confirm a new Quote;
- unknown payment: preserve Order and instruct status check, not immediate repayment;
- provider unavailable: retain safe retry state without asserting failure;
- failed fulfillment: keep verified payment history and open observable recovery/problem path;
- denied access: reveal no cross-account or recipient data;
- audit failure on a critical mutation: fail closed or place command in an explicit non-applied state.

## 21. API and event compatibility

OpenAPI 1.1 currently exposes only a minimal catalogue read, direct Order creation and a provider-named webhook. This FRS does not change it. `API_Gap_Matrix.csv` proposes provider-neutral, quote-first capabilities and records compatibility risks:

- caller-supplied buyer identity must not override authenticated server context;
- Order creation should consume a Quote rather than client product/amount truth;
- provider-named webhook is an adapter baseline, not provider approval;
- there is no public refund API in the target model;
- Order problem and internal mandatory remedy are distinct surfaces;
- Ownership/Entitlement handoff is versioned and idempotent.

Events are proposals until their schema/contract task is separately approved.

## 22. Screen and experience requirements

Commerce uses the Trust Layer on Public Web, Parent/Commerce and Operator planes. Child Play has no commerce screen.

Canonical screens in the current catalogue are `F-012`, `F-013`, `F-014`, `F-015`, `F-016`, `F-017`, `F-047` and `O-031`. Batch A delivers detailed requirements and deterministic BA evidence for `F-012` and `F-013`. Batch B covers `F-014`–`F-016` with two truthful Checkout blockers. Batch C covers canonical `F-017`/`F-047` and provisional Order Problem/Status evidence. It replaces the legacy Refund branch with an inert `OrderProblemCase` followed only by verified, independently approved mandatory remedy/correction; three Batch C states remain render-blocked. Batch D now covers 12 Operator screens with 180 state rows: 164 applicable, 151 rendered at two Operator viewports, 13 final-effect states owner-blocked and 16 not applicable. `O-031` is canonical; the remaining Operator IDs stay provisional. Human visual approval is pending and no production capability is authorized.

Every commerce screen must:

- present one clear primary action;
- state price due today, cycle, renewal date and cancellation effect when applicable;
- separate owned, subscription and physical value;
- avoid fake urgency, scarcity, reviews, badges and preselected expensive options;
- provide loading, error, offline, session, reduced-motion and large-text treatment where applicable;
- use user-facing Vietnamese rather than internal IDs or state names;
- keep human visual approval `PENDING` until a named human review occurs.

## 23. Non-functional requirements

- **Security:** deny by default, backend authorization, provider signature/replay controls, secret redaction and cross-account isolation.
- **Reliability:** command idempotency, optimistic versioning, outbox/workflow recovery and deterministic reconciliation.
- **Audit:** actor/service identity, reason, before/after safe state, correlation, idempotency and approval evidence for every mutation.
- **Performance:** Phase 7 selects internal pilot aging/escalation objectives in `OD-COP-022`; they are not a public/provider SLA and remain subject to Operations/Finance release co-sign and runtime measurement.
- **Accessibility:** WCAG-aligned contrast, keyboard/focus, semantic labels, 44×44 minimum targets, large text and reduced motion.
- **Privacy:** data minimization, purpose limitation, masked operator projection and no ChildProfile data in commerce.
- **Observability:** critical payment/ownership/audit facts are never sampled away; exact telemetry policy remains under programme governance.

## 24. Owner Decision gates

Open decisions are catalogued in `Owner_Decision_Gaps.csv`. They include public price/shipping disclosure, digital-only release, bundle discount, guest checkout, currency, tax/invoice, production provider/method/COD, shipping and stock reservation, quote/cart validity, promotion stacking, subscription start/retry/proration, cancellation after payment/fulfillment, chargeback details, gift contact/expiry and receipt format. Phase 7 has selected the Product baseline for Finance maker-checker authority, reconciliation operations and correction allowlist, but the applicable release co-signs and formal contracts remain open gates.

`OD-012` is not open: it is approved as no voluntary/change-of-mind or self-service refund, while mandatory remedies remain.

## 25. Acceptance and traceability

Acceptance features live under `tests/acceptance/catalogue_order_payment/`. Traceability lives in `docs/traceability/Catalogue_Order_Payment_Traceability.csv` and must connect requirement, rule, state, error, API/event gap, screen, test and implementation task.

Minimum release-blocking assertions include:

1. Cart and Order do not create ownership.
2. Return URL cannot verify payment.
3. Invalid/replayed/mismatched webhook cannot pay or fulfill an Order.
4. Duplicate commands/events do not duplicate Order, charge, fulfillment or provisioning.
5. Unknown payment does not encourage a second charge.
6. Verified payment is distinct from verified fulfillment.
7. Digital/physical partial fulfillment is visible.
8. No voluntary refund command, entity, state, event or UI exists.
9. Reporting an Order problem changes neither money nor rights.
10. Mandatory remedy and chargeback effects require verified source, audit and independent approval.
11. Owned core survives subscription expiry.
12. Child Play has no commerce/paywall.
13. No raw payment-card data or provider secret appears in storage, fixtures or logs.

## 26. Definition of Ready

- FRS, Business Rules, errors, states, permissions, API/event/data gaps and traceability are mutually consistent.
- Open decisions are explicit and are not rendered as product facts.
- Legal reviews the customer-facing no-voluntary-refund and mandatory-remedy wording.
- Provider remains neutral until decision and compatibility review.
- Screen Batches A–D have complete 15-state requirements, manifests, deterministic source and review evidence; all Owner-blocked states remain unrendered, provisional IDs remain provisional and human visual approval remains pending.

## 27. Definition of Done for this documentation phase

- All required Phase 1 artefacts exist under authorized paths and parse as UTF-8.
- No voluntary-refund flow remains in this module's requirements, tests, screens, API/event proposals or state machines.
- Mandatory remedies and chargeback remain explicit controlled exceptions.
- Gherkin covers happy, alternative, negative, security, retry, timeout and concurrency paths.
- Batch A–D screenshots come from the runnable prototype and remain `PENDING_HUMAN_REVIEW`; blocked states have no PNG and no provisional ID is promoted by visual evidence.
- Programme traceability identifies this FRS as documentation complete but production implementation not authorized.

## 28. Phase 6 reconciliation and implementation handoff

The Phase 6 reconciliation review confirms the requirement sequence and trust boundaries without authorizing production implementation. The detailed review and handoff are:

- `docs/reviews/Catalogue_Order_Payment_Reconciliation_Review.md`;
- `docs/reviews/Catalogue_Order_Payment_Implementation_Handoff.md`;
- `docs/reviews/Catalogue_Order_Payment_Implementation_Handoff_Checklist.csv`.

The documentation is ready for implementation planning with blockers. A future read-only, provider-neutral comparison slice may be planned only under a separately authorized task. Production reconciliation scheduling, payment-provider integration, correction apply, migration/RLS, fulfillment or Ownership/Entitlement provisioning remain blocked until the applicable decisions and versioned contracts are approved.

Known contract gaps are explicit: lifecycle transitions name create/match/review/close reconciliation events that are not yet catalogued, and same-key/different-payload rejection has no selected reconciliation error contract. Phase 6 does not invent either contract.

No provider has been selected. `OD-COP-018` remains open. No voluntary/change-of-mind or self-service refund flow is introduced.

## 29. Phase 7 decision and contract readiness

Phase 7 selects a provisional Product baseline and supplies a versioned documentation contract without authorizing production:

- `docs/decisions/CATALOGUE_ORDER_PAYMENT_PHASE_7_PROVISIONAL_DECISIONS_2026-07-22.md` records the Product Owner directive for `OD-COP-018` and `OD-COP-020..023`: Finance Operator proposes, a different Finance Approver decides, every non-zero or accounting/fulfillment/rights effect uses four-eyes control, recent-auth maxima are 15 minutes for review/proposal and 5 minutes for exact approval, and the correction allowlist excludes voluntary/self-service refund. Finance, Security, Legal, Safety and Architecture release co-signs remain pending where applicable.
- Reconciliation uses authenticated merchant-bank/acquirer settlement facts as cash-settlement truth, 15-minute incremental comparison, a `06:30 Asia/Ho_Chi_Minh` D-1 close and a rolling seven-day reread. Late evidence creates linked immutable reruns/backfills; it never rewrites a closed run or auto-applies a correction.
- `docs/requirements/03_catalogue_order_payment/Reconciliation_Contract_Proposal_v1.md` defines `COP-RECON-CONTRACT-1.0.0-PROPOSAL`, reconciliation API 039–045, lifecycle events 033–036, the idempotency-conflict error and data/concurrency/audit/outbox boundaries. It does not change production OpenAPI or database schema.
- `docs/reviews/O-031_Human_Visual_Review_Packet.md` inventories the 26 existing O-031 PNG for named-human review. Approval remains pending and no baseline is created.
- `SCREEN-COP-OP-ADJUSTMENT` remains provisional; its blocked final-effect states are not promoted or rendered.

OD-010 continues to require a provider-neutral gateway. payOS is now limited to an offline documentation/fixture profile because official guidance states there is no separate sandbox/staging; provider-connected payOS conformance is blocked by the no-production/no-live-money boundary. VNPAY may be researched later as a non-production conformance candidate, but this does not select a production provider. ODG-011, contracted settlement-feed evidence, cryptographic/operational due diligence and formal contract approval remain release gates. Voluntary/change-of-mind and self-service refund remain absent; verified mandatory remedy and chargeback remain controlled exceptions.

Phase 7 closes the Product-policy choice and the create/match/review/close, idempotency-conflict and data-boundary gaps at documentation-proposal level only. Required release co-signs, formal contract approval, production task authorization, migration/RLS planning, O-031 human visual approval and runtime evidence remain mandatory before production implementation.

## 30. Phase 8 release gate closure and sandbox readiness

Phase 8 starts only after the Phase 1–7 documentation baseline is integrated. That integration is recorded by documentation commit `d279442` and merge commit `4158105` on `master`; it does not authorize production implementation.

The ordered release-gate evidence is maintained in:

- `docs/reviews/Catalogue_Order_Payment_Phase_8_Release_Gate_Packet.md`;
- `docs/reviews/Catalogue_Order_Payment_Phase_8_Release_Gate_Checklist.csv`;
- `tests/acceptance/catalogue_order_payment/phase8_release_gate.feature`.

The direct Product Owner directive is recorded in `docs/decisions/CATALOGUE_ORDER_PAYMENT_PHASE_8_PRODUCT_OWNER_DOCUMENTATION_DECISION_2026-07-23.md`. Current Phase 8 status is `PRODUCT_DOCUMENTATION_BASELINE_APPROVED; CONTRACT_CANDIDATE_DOCUMENTATION_COMPLETE; EXTERNAL_COSIGNS_AND_HUMAN_VISUAL_PENDING`. Named-human Finance, Security, Operations, Legal, Safety and Architecture decisions remain mandatory and cannot be supplied by Codex.

The Phase 8 documentation remediation resolves concurrent first-use idempotency behavior, `If-Match` applicability, backfill proof, API catalogue status and reused-event versioning. The proposal now uses explicit successors `EVT-COP-037 / ReconciliationMismatchDetected.v2` and `EVT-COP-038 / PaymentCorrectionApplied.v2` while keeping the existing events unchanged. It is ready for external Architecture/API/Event/Data review as a documentation candidate; it is not an approved production contract and does not modify production OpenAPI, generated contracts, migrations, RLS or runtime code.

O-031 now visibly binds its CTA to one selected reconciliation record and restates the exact zero-money proposal, accounting treatment, unchanged fulfillment/rights, immutable history and next independent-review step in DEFAULT, CONFIRMATION and SUCCESS. Deterministic renders and copy gate pass; status remains `PENDING_HUMAN_REVIEW`, no visual baseline is promoted and `SCREEN-COP-OP-ADJUSTMENT` remains provisional.

Official payOS documentation still states that no separate sandbox/staging is available and that suggested tests use production API/real transactions, so provider-connected payOS conformance fails closed. VNPAY is recorded only as a future non-production conformance candidate because official documentation provides separate sandbox endpoints and server-to-server IPN controls. Neither provider is selected for production.

COP-I1 remains `NO_GO_PENDING_GATES`. A future GO decision may authorize only provider-neutral comparison logic with a fake adapter and no ability to move money, create fulfillment or change Ownership/Entitlement. Voluntary/change-of-mind and self-service refund remain absent; verified mandatory remedy and chargeback remain controlled audited exceptions.
