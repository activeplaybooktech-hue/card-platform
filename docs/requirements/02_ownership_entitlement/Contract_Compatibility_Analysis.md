# Ownership & Entitlement — Contract Compatibility Analysis

## Status and authority

- Status: `VERSIONED_CANDIDATE_PUBLISHED_READY_FOR_IMPLEMENTATION_REVIEW`.
- Date: `2026-07-21`.
- Candidate: `contracts/openapi/ownership-entitlement-1.2.yaml` version `1.2.0-rc.1` and 31 event payload schemas under `contracts/schemas/events/ownership-entitlement/1.2/`.
- Product authority: 25 module decisions approved and 9 adjacent P0 decisions signed provisional; zero open P0 decision rows.
- Production runtime: not present in this repository. Architecture, Security, Privacy and applicable Legal/Finance release review remain pending gates.

## Resolved incompatibilities

| Current 1.1 surface | Candidate 1.2 resolution | Compatibility behavior |
|---|---|---|
| Generic `entitlement.schema.json` conflates owned, Household-shared, subscription and school access | Separate `OwnershipRight`, `HouseholdAccessGrant`, `EffectiveEntitlementDecision`, source and offline-license projections | Keep 1.1 response unchanged; adapter maps only explicit source categories and never promotes shared/subscription access to ownership |
| `GET /v1/entitlements` has no deterministic source explanation | New ownership, source and effective-entitlement reads include fixed evaluation/policy/authorization/revocation/projection versions | Dual-read compares normalized decisions; mismatch is audited without exposing source or ChildProfile data |
| `POST /v1/packs/activate` accepts client `account_id` | `POST /v1/packs/activations` omits claimant identity and derives PersonAccount from authenticated server context | Legacy adapter rejects mismatched overrides and ignores only an exact self-match; new clients use 1.2 |
| `PackActivated` lacks domain split | `PackActivated`, `OwnershipRightCreated` and `HouseholdAccessGrantStateChanged` v1.2 schemas publish separate opaque references | Legacy event remains; adapter emits the legacy projection only after the atomic 1.2 commit |
| No activation status/dispute recovery | Stable activation outcome and privacy-safe dispute operations | Same idempotency key reconciles timeout-after-commit; no secret or other claimant is returned |
| No transfer/offline/recall/support lifecycle contract | All 30 capability rows map to 50 versioned operations and all 31 event rows map to schemas | Additive routes/events; legacy consumers are unaffected until migrated |
| Refund terminology could imply voluntary refund | No voluntary-refund operation. Public `POST /v1/order-problems` is report-only; internal adjustment accepts verified mandatory source facts | Existing Commerce obligations remain external; only mandatory/legal/contractual correction can affect entitlement |

## Compatibility classification

- API: additive major/minor candidate surface; no in-place semantic mutation to 1.1.
- Events: new versioned payload namespace. Existing event names may be bridged by adapters, but consumers must bind to schema version.
- Data: logical separation requires migration and backfill design; this candidate does not prescribe physical tables.
- Authorization: stricter claimant derivation and field-level projections are intentional security changes. Unknown actor/resource mappings fail closed.
- User experience: P0 evidence is complete but remains `PENDING` human visual review; no golden baseline is declared.

## Required implementation tests

1. Reject Public Card ID in the private-secret field and prove secret/digest absence from logs, traces, analytics, exceptions and support exports.
2. Prove body, query and header values cannot select another PersonAccount.
3. Prove idempotent replay, different-intent conflict and exactly one winner for concurrent activation/claim.
4. Prove ownership and Household access serialize and authorize as different concepts.
5. Permute all valid entitlement sources and prove byte-equivalent normalized decisions.
6. Prove expiry/revoke/version changes invalidate offline access within the bounded TTL while ownership remains.
7. Prove subscription expiry removes subscription access and preserves owned core.
8. Prove transfer payload/event contains no ChildProfile or prior Household/activity history.
9. Prove an order-problem report and browser redirect cannot change money or entitlement.
10. Prove Support self-approval, Agent mutation and unapproved recall application are denied and audited.

## Rollout and rollback

- Implement behind versioned routing and consumer feature flags.
- Run dual-read shadow comparisons before switching reads.
- Publish consumer compatibility results and event-consumer inventory before deprecating 1.1.
- Rollback routes/configuration only. Never delete or rewrite committed ownership, adjustment, ledger or audit history.
- Correct production facts with linked append-only entries and versioned events.

## Pending release gates

The candidate has no open Product Owner P0 decision. It still requires normal Architecture, Security, Privacy and applicable Legal/Finance review, runtime implementation, migration/RLS evidence, contract/integration/security tests and human visual review before production release.
