# Ownership & Entitlement — Owner Decision Record for 22 Decisions

- Decision set: `OWNERSHIP_ENTITLEMENT_22`
- Decision authority: Product Owner via direct task directive
- Decision date: `2026-07-21`
- Effective scope: consumer v1 Ownership & Entitlement baseline
- Status: `APPROVED_PRODUCT_OWNER`
- Source proposal: `docs/decisions/OWNERSHIP_ENTITLEMENT_22_OPEN_DECISIONS_RECOMMENDATION_PACKAGE.md`
- FRS changed by this record: `NONE`
- Production implementation authorized by this record: `NONE`
- Legal, Privacy, Security, Finance and Safety implementation gates: `REMAIN REQUIRED`

## 1. Owner directive and interpretation

Product Owner approved the 22-decision recommendation package with one explicit change: **consumer v1 does not provide a voluntary refund or change-of-mind refund; a completed purchase is intended for use**.

For a legally and operationally implementable baseline, this directive means:

1. No self-service or discretionary refund feature is included in consumer v1.
2. There is no voluntary refund merely because the purchaser changes their mind, has activated the pack, downloaded content or started using it.
3. This decision does not remove mandatory remedies for duplicate/incorrect charging, non-fulfillment, seller fault, goods or services not conforming to commitment, safety recall, fraud correction, or any remedy required by applicable law.
4. Replacement or correction is preferred where lawful and safe. A mandatory return of money, if required, is a controlled Commerce/Legal exception and not a voluntary refund promise.
5. Chargeback is a payment-provider dispute process, not a refund feature, and remains governed separately by `OE-ODG-018`.
6. No UI may state an absolute “không hoàn tiền trong mọi trường hợp” promise. Customer-facing terms require Legal approval and must disclose applicable exceptions before purchase.

The source proposal remains historical review evidence. This record is the authoritative Product Owner outcome for the 22 IDs below.

## 2. Approved decisions

| ID | Approved Product Owner decision |
|---|---|
| `OD-012` | No voluntary refund/change-of-mind refund in consumer v1, before or after activation. No self-service refund capability. Mandatory payment correction, non-fulfillment, seller-fault, non-conformity, safety-recall and legally required remedies remain exception paths outside the voluntary-refund policy. |
| `OD-015` | A claimed pack may be transferred through two-party acceptance and a 48-hour cooling-off period. Support exceptions require independent dual approval. |
| `OD-016` | Offline TTL is source/risk based: owned-owner 30 days, Household grant 14 days, subscription 7 days and temporary access at most 72 hours; safety-sensitive access may be online-only or shorter. |
| `OD-042` | Account deletion is not blocked solely by ownership. Offer transfer, relinquishment or deactivation, with 14-day cooling-off; then unlink/delete personal data and preserve only the minimum pseudonymized ledger supported by an approved retention basis. |
| `OE-ODG-001` | Hybrid source trigger: account-bound D2C creates `PENDING` only from verified payment and becomes `ACTIVE` after fulfillment; anonymous retail/gift becomes `ACTIVE` through private activation; digital-only becomes active at verified fulfillment; subscription does not create ownership. |
| `OE-ODG-002` | Consumer v1 has no B2B/school ownership exception. Future organization licensing/seats use a separate model and decision. |
| `OE-ODG-004` | Activation credentials use `ISSUED -> ACTIVE -> CONSUMED`, with `REVOKED`, `EXPIRED` and `REPLACED` alternatives. A credential does not routinely expire while its pack remains supported; replacement atomically revokes the prior credential. |
| `OE-ODG-005` | Use progressive multidimensional throttling: delay after failures, purpose-bound step-up at 10 failures per 24 hours, and activation-only hold/risk review at 20 per 24 hours. Remote failures never permanently lock the account. Thresholds are server policy and not exposed in client copy. |
| `OE-ODG-006` | Tiered retention: accounting/financial records 10 years after terminal state only when legally classified as such; non-accounting ownership records active plus 24 months; credential metadata 24 months after terminal state; failed-attempt evidence 90 days; dispute evidence 180 days after closure, subject to approved legal hold/deletion rules. |
| `OE-ODG-007` | Claim dispute requires at least two independent proof categories. Raw secrets are never requested or stored. Support triages, an independent reviewer decides, ownership-impacting outcomes require dual approval, and dispute evidence is retained 180 days after closure unless an approved exception applies. |
| `OE-ODG-008` | Co-admin may read and propose. The owner `PersonAccount` must confirm every create/change/revoke of a `HouseholdAccessGrant`. |
| `OE-ODG-010` | Entitlement mutations use purpose-bound step-up: activation/grant mutations require authentication age at most 15 minutes; transfer, deletion and high-risk support actions at most 5 minutes; risk event, new device or recovery forces immediate step-up. |
| `OE-ODG-011` | `MOD-ENT` is authoritative for activation credential and claim state. `MOD-PHYSICAL` owns manufacturing, sale and recall provenance. Synchronization uses versioned outbox/events and never a distributed dual write. |
| `OE-ODG-012` | Maximum 5 active offline-licensed devices per `OwnershipRight`/source in consumer v1. Trusted-device count is not the offline-license count. |
| `OE-ODG-013` | No concurrent-play cap for owned core within one active Household in consumer v1. Abuse controls operate on grant, device and source invariants, not a ChildProfile score or account-level play limit. |
| `OE-ODG-014` | Allow 1 self-service transfer per `OwnershipRight` in a rolling 90-day period. Additional transfers require independent support dual review. Transfer is blocked during chargeback, claim dispute, recall, legal hold, account deletion or another active transfer. Because voluntary refund is out of scope, no voluntary-refund conflict state is created; a legally required monetary-remedy case still blocks transfer until resolved. |
| `OE-ODG-015` | Gift invitation expires after 30 days and may be reissued. Purchaser may revoke/reassign before claim. The separate physical activation credential has no routine expiry while the pack remains supported. |
| `OE-ODG-016` | Provider-aware subscription grace is at most 7 days. Do not issue a new offline license during grace. Downgrade preserves owned core and data and requires an owner choice for excess subscription resources. |
| `OE-ODG-017` | No voluntary refund after activation and no voluntary-refund-driven mutation of `OwnershipRight`, `HouseholdAccessGrant` or physical ownership in consumer v1. Mandatory correction/remedy cases are processed only from verified Commerce/Legal source facts, preserve append-only provenance and apply an explicitly approved compensation effect. |
| `OE-ODG-018` | Chargeback opens a case and suspends only the affected source and conflicting mutations. The customer has a 30-day appeal window. Permanent source revocation requires a verified outcome and independent approval; reversal reinstates the source. Owned core from independent sources is preserved. |
| `OE-ODG-019` | Recall compensation is severity-based. Apply the exact safety block immediately. Prefer replacement. Preserve a safe digital subset only with Safety approval. If replacement is unavailable or unsuitable, apply the mandatory remedy approved by Legal/Safety; this exception is not a voluntary-refund feature. |
| `OE-ODG-020` | Support never directly adjusts ownership. An allowlisted workflow service applies approved outcomes. Independent dual approval is mandatory for ownership, claim, transfer, chargeback, recall and legally required compensation exceptions. Agent actors are denied. |

## 3. Locked refund boundary

The phrase “mua là phải dùng” is a commercial scope decision, not permission to:

- retain money for an unfulfilled or duplicate transaction;
- force use of an unsafe or recalled product;
- disclaim seller-fault or non-conformity obligations;
- prevent a payment-provider chargeback process;
- erase or rewrite ownership, finance or audit history;
- use dark patterns, hidden terms or absolute customer-facing claims.

Any mandatory monetary remedy must be represented as an exception/correction with verified source facts, idempotency, append-only accounting/entitlement adjustments and separation of duties. It must not silently become a general refund feature.

## 4. Approval boundaries

- These 22 IDs are closed at Product Owner level as `APPROVED_PRODUCT_OWNER_2026-07-21`.
- The three previously approved IDs `OD-014`, `OE-ODG-003` and `OE-ODG-009` remain unchanged.
- Numerical thresholds are approved Product policy for consumer v1 but remain server-side, versioned and subject to telemetry-driven change through a new Owner Decision.
- Retention, consumer terms, safety compensation and mandatory-remedy handling cannot pass an implementation/release gate without the named Legal/Privacy/Finance/Safety review.
- This record does not modify the FRS, API, event contract, database, RLS, UI implementation, test baseline or production behavior.

## 5. Required propagation work (not performed here)

1. Update the FRS, business rules, state transitions, permissions, error catalogue and traceability under a separately authorized documentation-propagation task.
2. Remove voluntary-refund journeys and UI promises from v1; retain explicit mandatory correction/remedy and chargeback paths.
3. Perform contract compatibility analysis and create approved implementation task briefs before production code or schema work.
4. Obtain Legal approval for pre-purchase wording and mandatory-remedy matrix; obtain Privacy/Security/Finance/Safety sign-off where assigned.
5. Re-run independent review after propagation. No automatic approval or visual baseline approval follows from this record.

## 6. Regulatory reference gate

The final customer terms and exception matrix must be checked against the then-current Vietnamese consumer-protection framework, including Luật Bảo vệ quyền lợi người tiêu dùng 19/2023/QH15 and Nghị định 55/2024/NĐ-CP. This record is a Product Owner decision record, not legal advice.
