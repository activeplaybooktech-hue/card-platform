# Ownership & Entitlement — P0 Provisional Dependency Decision Record

- Decision authority: Product Owner via direct task directive
- Signed date: `2026-07-21`
- Effective scope: consumer v1 Ownership & Entitlement requirement/contract baseline
- Status: `PROVISIONAL_PRODUCT_OWNER_SIGNED`
- Supersedes open status for the IDs below only within the consumer v1 Ownership & Entitlement baseline
- Production release: requires the named domain/legal/security co-sign gates
- Human visual approval: not granted by this record

## 1. Purpose

This record closes the P0 decision dependencies that prevented the approved Ownership & Entitlement decisions from being propagated into a complete, testable baseline. `PROVISIONAL_PRODUCT_OWNER_SIGNED` is an executable requirement choice, not a production-release approval. A failed named release gate reopens only the affected decision through a new versioned decision record.

## 2. Signed provisional decisions

| ID | Signed provisional decision | Required release co-sign |
|---|---|---|
| `OD-007` | Before login, a purchaser may see product identity, physical/digital composition, owned core versus subscription, availability, seller identity, expected VND price/tax treatment, shipping estimate and the no-voluntary-refund terms with mandatory-remedy exceptions. Exact final charge and delivery commitment are shown before order confirmation. | Product; Commerce; Legal |
| `OD-008` | Consumer v1 may sell a limited allowlist of released digital-only products web-first. Family App consumes existing entitlement and does not open an external PSP checkout for in-app digital content. A digital-only purchase creates owned digital core only after verified fulfillment and never creates physical ownership or an activation credential. | Product; Commerce; Mobile Distribution; Legal/Finance |
| `OD-009` | Consumer v1 has no automatic multi-SKU bundle discount. A physical pack plus its included digital twin is one disclosed product value, not a fabricated discount. Future promotions require a new versioned decision. | Product; Commerce; Finance/Legal |
| `OD-010` | Payment integration is provider-neutral behind a server-side gateway. payOS is the provisional v1 candidate only after payment, signed-webhook, reconciliation, settlement, SLA, DPA and mandatory-correction scorecard gates pass. Browser return/cancel parameters never create ownership; only verified provider/reconciliation facts may advance fulfillment. | Product; Finance/Commerce; Security; Procurement/Legal |
| `OD-011` | Physical inventory is not reserved in cart. A payment intent atomically reserves stock for 15 minutes and may extend once for at most 10 minutes only from a verified provider `PENDING` fact. Verified payment converts the reservation to allocation; cancel/fail/timeout releases idempotently. A late success must reacquire atomically or enter a non-fulfillment mandatory-remedy case. | Product; Commerce/Inventory; Operations |
| `OD-013` | Electronic invoice behavior is policy-driven by Finance/Tax and triggered from verified order/fulfillment facts, never browser redirect. Physical, digital and mixed lines use the legally approved timing/classification; correction creates a linked replacement/adjustment document and never rewrites the original. | Finance/Tax; Legal; Product; Commerce |
| `OD-038` | Ownership-impacting P0 support cases use severity-based targets: safety/cross-household data exposure is escalated immediately; ownership/payment/activation incidents receive priority triage; ordinary requests use published business-hour targets. Exact public SLA wording is an Operations release gate and must not promise resolution time that staffing cannot meet. | Product; Support Operations; Safety/Security |
| `OD-041` | Apply tiered retention from `OE-ODG-006` to Ownership & Entitlement. ChildProfile and broader DSR schedules remain controlled by Privacy/Identity. No legal hold is indefinite: it requires purpose, owner, review date and release event. DSR response and deletion clocks use the current Legal-approved schedule at launch. | Legal Counsel; Privacy/Data Owner; Product |
| `OE-ODG-021` | `MOD-SAFETY` owns recall authoring and approval. An authorized Safety author creates a versioned draft; a different authorized Safety approver signs exact scope, severity and effective time. An allowlisted Safety workflow activates/supersedes/retires the approved version. Support may intake/read a masked case but cannot author, approve or activate; Agent is denied. | Product; Safety; Security; Legal |

## 3. Locked implementation implications

1. These decisions are server-side/versioned policy and must not be hard-coded as client authority.
2. Payment redirect, Public Card ID, Household role and client-provided account ID never create ownership.
3. “No voluntary refund” does not suppress mandatory correction/remedy, chargeback or recall compensation.
4. Digital-only behavior is conditional on catalogue allowlist and web-channel eligibility; it does not authorize in-app external payment routing.
5. Recall always uses author/approver separation and exact-scope activation.
6. All numerical provisional values require telemetry and a new decision record to change; implementation may not silently drift.

## 4. Decision status resolution

For the consumer v1 Ownership & Entitlement baseline, the effective status of each ID in section 2 is `PROVISIONAL_PRODUCT_OWNER_SIGNED_2026-07-21`, even if an older research/gap register still carries `OPEN` as historical source status. This record and the module decision register are the authoritative outcome overlay until programme-wide registers are reconciled.

## 5. Release gates

- Legal/Finance approve consumer terms, invoice timing, mandatory-remedy matrix and payment-provider commercial capability.
- Privacy/Legal approve retention/legal-hold schedule.
- Security approves payment-webhook verification, recall signing evidence, purpose-bound recent authentication and secret/log controls.
- Safety approves recall authority and exact severity/action model.
- Operations verifies support staffing before any public SLA commitment.

Failure of a release gate is not permission to invent a fallback. It creates a versioned decision change and keeps the affected production capability disabled.
