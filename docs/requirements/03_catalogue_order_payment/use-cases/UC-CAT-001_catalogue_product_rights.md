# UC-CAT-001 — Catalogue, product detail and rights disclosure

## 1. Metadata

- Capability: `CAP-01`; `CAP-05`
- Feature: `CAT-001`
- Module owner: `MOD-CATALOG`
- Priority: `P0`
- Status: `DRAFT_FOR_OWNER_REVIEW`
- Subflows: `COP-SF-001`; `COP-SF-002`

## 2. Actors

- Primary: `ADULT_PUBLIC`, authenticated adult/`R-OWNER`.
- Secondary: `R-CAREGIVER` for public read; `MOD-ENT` safe badge projection.
- Prohibited: ChildProfile, Child Play and AI Agent as commercial approver.

## 3. Goal

The adult understands what a released Product/Offer contains, what is owned, what is subscription-based, what is physical and whether it is available before entering Cart.

## 4. Trigger

The adult opens catalogue, filters products, follows a released deep link or selects a Product card.

## 5. Preconditions

- Public catalogue projection is available.
- Product/Offer version is released and within its effective window.
- Exact price/tax/shipping copy is shown only when approved by `OD-007` and Legal.

## 6. Success postconditions

- A released product list or detail is displayed.
- Any ownership badge is caller-scoped and advisory.
- No Cart, Order, Payment, fulfillment, ownership or entitlement is created.

## 7. Minimum guarantee on failure

No draft product, unpublished price, private ownership provenance, other Household data or internal eligibility reason is disclosed.

## 8. Scope and out of scope

In scope: browse, filter, product detail, availability, offer comparison and rights disclosure. Out of scope: Product authoring, Checkout, payment, activation and Child Play.

## 9. Main flow

1. Client requests released catalogue with filter/channel context.
2. Backend validates public/authenticated context and returns eligible versions.
3. Adult filters by age, topic or Product type.
4. Adult opens `F-013` Product Detail.
5. Backend returns released Product/Offer disclosures and, for an authenticated adult, a safe rights badge projection.
6. UI separates “Bạn nhận được”, “Phần thuộc về bạn”, “Quyền theo gói” and “Sản phẩm giao tận nơi” when applicable.
7. Adult selects one eligible Offer and proceeds to Cart only if the Offer is purchasable.

## 10. Alternative flows

- Guest sees public projection without private badge.
- Authenticated adult sees already-owned advisory.
- Physical product shows box contents and shipping applicability.
- Combo shows independent digital and physical fulfillment.
- Subscription shows cycle/renewal/cancellation only when approved data exists.

## 11. Exception flows

- Product missing/retired/unavailable: show safe state and return to catalogue.
- Price not available: product may remain discoverable but purchase CTA is disabled.
- Region/device/stock incompatibility: explain safe category without exposing internal rules.
- Offline: show deterministic cached public content only if freshness policy permits; no purchase claim.

## 12. Business Rules

`BR-CAT-001..006`, `BR-ETHICS-001..003`, `BR-CART-001`.

## 13. Field validation

- Filters use allowlisted enum/opaque IDs and bounded page size.
- Product ID is opaque and non-enumerating.
- Age/topic/product type must be recognized values; unknown filters return validation error or no results without broadening access.

## 14. Authorization and recent auth

Public released read is allowed. Authenticated badge read derives PersonAccount from server context. Recent auth is not required for browse. Cross-account/Household provenance is denied.

## 15. Privacy

No ChildProfile is needed. Catalogue analytics must not attach child identity. Ownership badge reveals only the current adult's safe result, not source/payment history.

## 16. Audit

Product/Offer publication is audited. Public browse need not create a financial audit record; security-relevant abuse and private badge access follow policy.

## 17. UI screens and states

- `F-012` Catalogue: Batch A detailed requirement.
- `F-013` Product Detail and Offer selector: Batch A detailed requirement.
- Both evaluate exactly 15 Active Playbook states and remain pending human visual approval.

## 18. Data read/write

Reads released ProductVersion, Offer, Price disclosure status, availability and safe MOD-ENT badge projection. Writes no business aggregate during browse.

## 19. Transaction boundary

Read projections are consistent to returned version/effective time. A Product/Offer activation is a separate operator transaction and outbox event.

## 20. Idempotency

GET is safe. Any future preference/write is outside this Use Case. Adding to Cart belongs to `UC-COM-001` and requires idempotency.

## 21. Concurrency

If a Product/Offer changes between list and detail, detail returns current version/availability. Client never combines list price with a later Order.

## 22. API mapping

`API-COP-001..004`. Current baseline only partially supports `GET /v1/catalog`.

## 23. Event mapping

Consumes publication projections from `EVT-COP-002..005`. Browse emits no domain event.

## 24. Error and recovery

`PRODUCT_NOT_FOUND`, `PRODUCT_NOT_AVAILABLE`, `PRODUCT_RETIRED`, `OFFER_NOT_AVAILABLE`, `PRICE_NOT_AVAILABLE`, `STOCK_UNAVAILABLE`, `SERVICE_PERMISSION_DENIED`.

## 25. Telemetry

Allowed: catalogue viewed, filter category, product/offer viewed and safe availability category. Prohibited: child identity, address, payment data, provider data, private entitlement provenance or raw search text containing PII.

## 26. NFR

Provider/network-independent deterministic prototype; accessible filters; stable pagination; versioned caching; no invented latency/SLA.

## 27. Gherkin acceptance

Covered by `tests/acceptance/catalogue_order_payment/catalogue.feature` and `ethical_commerce.feature`, including guest/authenticated, multi-topic, unavailable, owned/subscribed disclosure, offline and language-gate cases.

## 28. Negative security

- Guessing Product ID cannot expose draft data.
- Supplying another account/Household cannot change badge scope.
- Client price/availability overrides are ignored or rejected.
- Child Play routes cannot render catalogue or purchase CTA.

## 29. Dependencies

Identity server context, MOD-ENT safe badge projection, released Product/Offer/PriceBook, design standard, Legal-approved disclosure.

## 30. Owner Decisions

`OD-007`, `OD-008`, `OD-009`, `OD-COP-002`, `OD-COP-006`, `OD-COP-007`, `OD-COP-015`.

## 31. Traceability

`UC-CAT-001 → BR-CAT-* → F-012/F-013 → API-COP-001..004 → catalogue.feature → Catalogue_Order_Payment_Traceability.csv`.

## 32. Definition of Ready

- Released model and rights language mapped.
- Unresolved price/tax/shipping values blocked rather than invented.
- Batch A screen requirements and fixtures exist.

## 33. Definition of Done

- Guest/authenticated and all error states testable.
- Owned/subscription/physical meaning is distinct.
- No Child Play commerce or false commercial claim.
- Human visual approval remains an explicit gate.

## 34. Implementation task boundary

Future task placeholder: `TASK-COP-IMPLEMENTATION-PENDING`. This FRS does not authorize code, contract or data changes.

## 35. Approval boundary

Codex cannot mark Product/Offer, requirement visual or production baseline approved. Product Owner, Legal and human visual reviewers remain required where identified.
