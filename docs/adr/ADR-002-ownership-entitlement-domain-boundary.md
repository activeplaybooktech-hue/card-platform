# ADR-002: Ownership & Entitlement domain and contract boundary

- Status: `PROVISIONAL_PRODUCT_OWNER_SIGNED; ARCHITECTURE_SECURITY_PRIVACY_RELEASE_REVIEW_PENDING`
- Date: `2026-07-21`
- Product authority: direct Product Owner task directive dated 2026-07-21
- Related decisions: `OD-012`, `OD-014..016`, `OD-042`, `OE-ODG-001..021`, `OD-007..011`, `OD-013`, `OD-038`, `OD-041`
- Candidate contracts: `contracts/openapi/ownership-entitlement-1.2.yaml`; `contracts/schemas/events/ownership-entitlement/1.2/`

## Context

The canonical 1.1 contract represents owned, shared, subscription and school access through one generic entitlement shape. Its pack activation request also accepts a caller-provided `account_id`. This makes claimant authority ambiguous, prevents deterministic source explanation and leaves timeout, transfer, offline, recall and mandatory-remedy recovery without versioned operations or events.

The repository does not contain the production Core API, database or mobile/operator source trees. This ADR therefore defines the approved boundary and a versioned implementation candidate; it does not claim a deployed runtime.

## Decision

1. `OwnershipRight` belongs to one adult `PersonAccount`. A `Household`, its owner role, membership or `ChildProfile` never proves or receives ownership.
2. `HouseholdAccessGrant` is a separately revocable authorization derived from an `OwnershipRight`. An `R-COADMIN` may read or propose; only the OwnershipRight holder confirms a mutation.
3. Effective entitlement is a deterministic, order-independent calculation over an immutable snapshot. It unions independently valid allows and then applies only exact, approved safety denies. An unknown source denies only the affected capability and does not erase another valid source.
4. Pack activation derives the claimant exclusively from the authenticated server context. The command contains a private one-time secret, never `account_id`; credential consumption, pack claim, right creation, explicit initial grant, ledger, audit, outbox and idempotency outcome commit atomically.
5. All POST/DELETE commands require correlation and idempotency. State-changing workflows use expected versions, deterministic lock order, stable replay and privacy-safe recovery.
6. Offline authorization is a signed bounded artifact, not ownership. It carries device, member/ChildProfile, source, capability, expiry, policy, authorization and revocation versions. Maximum registered devices are five per adult. Maximum TTL is 30 days for owned access, 14 days for Household-shared access, 7 days for subscription access and 72 hours for an active safety-sensitive scope.
7. Subscription expiry removes only subscription-source capabilities and always preserves independently owned digital core. The signed grace period is seven days.
8. Transfer is participant-bound, requires recent authentication from both adults, permits one self-service transfer per OwnershipRight per rolling 90 days and never copies or exposes ChildProfile, Household, play, learning, device or payment history.
9. Consumer v1 exposes no voluntary/change-of-mind refund command. A customer may report an order problem, but only a verified Commerce/Legal/reconciliation fact can create an append-only `MandatoryRemedyAdjustment` and an exact approved entitlement effect. Mandatory statutory or contractual remedies remain available.
10. Recall is authored in `MOD-SAFETY`, independently approved and applied by an allowlisted workflow. Support reads a masked projection only. Support adjustments require different proposer and approver identities; the owning domain workflow applies the exact approved action. Agents are denied proposal-as-human, approval, mutation and publication.
11. The generic 1.1 entitlement and activation surfaces remain unchanged for compatibility. The 1.2 candidate is additive. A compatibility adapter must never promote shared/subscription access to ownership or trust a legacy client account override.

## Consequences

- The implementation needs separate persistence/projections for ownership, Household access, source facts, adjustments and offline-license lineage, with RLS defense in depth and no direct client PostgREST writes.
- Legacy consumers require dual-read comparison and a migration plan before deprecation.
- Runtime rollout must provide migration/rollback or forward-fix notes, RLS tests, concurrency tests, secret-redaction evidence, schema compatibility tests and observability.
- Product policy is signed. Architecture, Security, Privacy, Legal/Finance where applicable, and human visual review remain explicit release gates; they are not represented as completed by this ADR.

## Rejected alternatives

- Making Household the owner: rejected because membership and governance changes would become asset transfers.
- Treating public QR/Data Matrix identifiers as ownership proof: rejected as copyable and enumerable.
- Mutating the 1.1 contract in place: rejected because it would silently change semantics for existing consumers.
- Allowing Support or Agent direct writes: rejected because it breaks separation of duties and auditability.
- Using client redirect as financial or ownership truth: rejected because redirects are replayable and not authoritative.

## Rollout and rollback boundary

The candidate may be implemented behind versioned routing and feature flags. Rollback disables new routing and resumes legacy reads; committed ledger, ownership, adjustment and audit entries are never deleted or rewritten. Any forward-fix creates a linked correction and a new event version.
