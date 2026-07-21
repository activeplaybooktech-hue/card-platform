# UC-ENT-001 / OE-SF-003 — Household access and effective entitlement

## 1. Document metadata

- Status: `APPROVED`
- Baseline: `OWNERSHIP-ENTITLEMENT-1.0`
- Phase: `PHASE_1`
- Priority: `P0`
- Last updated: `2026-07-21`
- Visual scope: `P0_BATCH_A_COMPLETE_PENDING_HUMAN_REVIEW`
- Production implementation: `NOT AUTHORIZED`

## 2. Capability ID

`CAP-06` — Quyền sở hữu và quyền thụ hưởng.

## 3. Feature ID

`ENT-001` — Claim gói và vòng đời quyền sở hữu.

## 4. Use Case ID

- Canonical Use Case: `UC-ENT-001`
- Specification Subflow: `OE-SF-003`
- Subflow title: `Household access and effective entitlement`

## 5. Module owner

- Primary: `MOD-ENT`
- Identity/scope dependency: `MOD-IAM`
- Offline delivery dependency: `MOD-PACK` in Phase 2
- Audit dependency: `MOD-AUDIT`
- Accountable requirement owner: `Product Owner signed 2026-07-21; Entitlement Domain Owner release review pending`

## 6. Primary and secondary actors

- Primary: `ADULT_AUTHENTICATED` ownership holder for permitted grant management; `OwnershipRight.owner_person_account_id` must equal the server-derived caller.
- Consumers: authenticated Household members within active membership and ChildProfile scope. `R-COADMIN` may read/propose but Owner PersonAccount confirms every grant mutation; `R-CAREGIVER` is use/read only.
- Secondary: effective-entitlement resolver service, Identity authorization service and audit/outbox publisher.
- Denied: ChildProfile as an Auth actor, public actor, AI Agent and unknown service identity.

## 7. Business goal

Cho phép OwnershipRight cấp quyền sử dụng có kiểm soát cho Household mà không chuyển ownership, đồng thời resolve quyền hiệu lực chính xác cho adult member, device và ChildProfile scope từ nhiều nguồn.

## 8. Trigger

- Owner requests an access grant, change, move or revoke action.
- Adult/member opens protected content or library query.
- Membership, role/child scope, device, grant or source version changes.
- One entitlement source expires/revokes while another remains valid.

## 9. Preconditions

- OwnershipRight exists and is in an allowed state.
- Target Household exists and is within the actor's authorized resource scope.
- Actor is authenticated; mutation commands meet recent-auth policy when required.
- Expected resource/authorization versions and idempotency/correlation context are available.
- ChildProfile belongs to the Household; device is only a guard/scope, never ownership proof.

## 10. Success postconditions

- Grant mutation produces exactly one valid HouseholdAccessGrant state/version and ledger/audit/outbox evidence.
- OwnershipRight remains bound to its PersonAccount owner.
- Resolver returns an explainable set of active sources and effective scope.
- Revoked membership/grant no longer supplies new effective access after the committed authorization/revocation version.
- One source becoming unavailable does not remove access supplied independently by another active source.

## 11. Minimum guarantee on failure

- OwnershipRight and HouseholdMembership are not modified by a failed grant command.
- No partial grant/ledger/outbox mutation.
- Resolver denies or returns unavailable without confirming cross-Household resources.
- Offline completion/revocation is not falsely claimed; detailed offline behavior belongs to Phase 2.

## 12. In scope

- Create/read/change/revoke logical HouseholdAccessGrant requirements.
- Membership and ChildProfile scope evaluation.
- Effective Entitlement resolver inputs/output and multiple-source behavior.
- Idempotency, concurrency, audit, privacy and cache-version requirements.

## 13. Out of scope

- Subscription, Gift, OfflineLicense, Transfer, Mandatory Remedy, Recall compensation và Support Adjustment lifecycle details outside this subflow.
- Production capacity tuning beyond the signed Household/grant limits.
- UI, API, schema, migration, RLS or production code.

## 14. Main flow

1. Authenticate the adult actor or allowlisted resolver service.
2. Resolve canonical actor, active membership, Household/child resource scope and authorization version.
3. Load OwnershipRight and verify its owner/state/source permit an access grant.
4. Authorize the requested grant command; unknown permission denies.
5. Validate explicit adult-owner confirmation, target Household, expected grant version and the invariant that no other HouseholdAccessGrant is active for the OwnershipRight.
6. Resolve idempotency and lock/compare the ownership-level active-grant identity.
7. Create or update HouseholdAccessGrant without changing OwnershipRight owner.
8. Append ledger, audit, outbox and idempotency outcome atomically.
9. For a content request, resolver loads active grants, membership/child/device guards and all other entitlement sources.
10. Resolver returns available/unavailable result with permitted source categories and scope, not internal secrets/risk data.

## 15. Alternative flows

- Existing same active grant/same intent: return idempotent current result.
- Member has multiple active sources: evaluate them independently and return an explainable source-specific merged result; a scoped safety deny overrides only the affected resource/capability.
- One source expires/revokes: retain access if another source independently grants it.
- Owner leaves a Household: ownership remains; access depends on remaining approved grant/membership context.
- Read-only member: may use permitted content but cannot mutate grant.

## 16. Exception flows

- OwnershipRight unavailable/suspended: deny new grant; impact on existing grant requires an approved transition.
- Target Household outside resource scope: generic access denied, no existence confirmation.
- Revoked membership or invalid child scope: effective entitlement unavailable for that actor/scope.
- Stale resource/authorization/revocation version: conflict and refresh, no overwrite.
- Concurrent grant/revoke: one version wins; stale loser receives current state.
- Audit/outbox failure: rollback grant mutation.
- Agent/Support direct mutation: deny unless a future controlled workflow explicitly authorizes it.

## 17. Business Rules

- `BR-GRANT-001..014` and `BR-ENT-009..014` in module Business Rules.
- Related canonical rules: `BR-IAM-004..007`, `BR-ENT-003`, `BR-ENT-005`, `BR-ENT-006`, `BR-SEC-003`.

## 18. Field validations

- OwnershipRight, grant, Household, membership, device and ChildProfile IDs are opaque and type-correct.
- Target Household cannot be inferred solely from a client-selected ID; backend verifies relationship/scope.
- Child scope is an allowlisted set of ChildProfile IDs belonging to the Household.
- Expected version is mandatory for update/revoke.
- Source category belongs to the published allowlist; unknown source fails closed.
- No raw secret, provider payload or unrestricted reason is accepted into ledger/audit.

## 19. Authorization

- Core API/resolver is the enforcement point.
- `ADULT_AUTHENTICATED` may manage a grant only when the OwnershipRight belongs to that server-derived PersonAccount and policy permits; Household `R-OWNER` role alone is insufficient.
- `R-COADMIN` may read a safe projection and propose a grant change; it cannot apply. The adult OwnershipRight holder confirms every create/change/revoke command under OE-ODG-008.
- `R-CAREGIVER` consumes access only within active membership and child scope; cannot mutate ownership/grants.
- `R-SUPPORT`, `R-SECURITY` and `R-AGENT` have no direct grant path.
- ChildProfile is not an authenticated principal.

## 20. Recent-auth requirement

- Sensitive grant create/change/revoke requires server-side recent-auth according to the approved action matrix.
- Exact entitlement-specific TTL/purpose mapping is server-owned and versioned under OE-ODG-010; the client does not hard-code or choose it.
- Resolver reads do not elevate privilege based on a recent-auth UI flag.

## 21. Rate limit and risk control

- Grant mutation and entitlement-resolution queries use versioned server-side rate limits.
- Rapid Household switching, repeated cross-scope IDs and abnormal device/membership combinations may produce risk telemetry without exposing thresholds.
- Risk signals cannot directly transfer ownership or grant access without an approved command.

## 22. Privacy

- Members see only source category/scope needed to understand their own access.
- A caregiver does not receive owner payment data, secret, support proof or another Household's details.
- ChildProfile data remains minimal and is never used for behavioral advertising.
- Resolver denial does not confirm another Household, membership or ownership exists.

## 23. Audit

Grant mutation audit includes opaque actor, ownership, grant and Household IDs; before/after state/scope allowlist; policy/resource/authorization versions; outcome; idempotency/correlation refs. Resolver reads may use minimized authorization decision telemetry; sensitive cross-scope denials are audited according to security policy.

## 24. UI screens and states

Phase 1 creates no visual artefact. Future screen references are `F-045` for ownership/grant management and `F-024/F-025` for source/effective access display. Select/revoke dialogs, full 15-state matrix, prototype, PNG and manifest belong to a later visual batch.

## 25. Data read/write

- Read for mutation: OwnershipRight, target Household, actor/membership scope, existing grant, policy and versions.
- Write for mutation: HouseholdAccessGrant, EntitlementLedgerEntry, audit/outbox and idempotency outcome.
- Read for resolver: active sources/grants, membership/child/device guards, policy/time/version/recall signal.
- Resolver has no ownership/grant write side effect.

## 26. Transaction boundary

Grant create/change/revoke, ledger, audit, outbox and idempotency outcome commit atomically. Membership changes remain owned by Identity workflows; resolver observes their committed versions rather than mutating them.

## 27. Locking

- Use a deterministic OwnershipRight-level active-grant uniqueness guard and expected-version compare-and-set.
- Concurrent mutation must serialize or conflict without duplicate active grants.
- Exact database lock/index design is deferred to implementation planning.

## 28. Idempotency

- Same key + same grant intent returns original result.
- Reused key + different target/action/scope returns `IDEMPOTENCY_KEY_REUSED`.
- Business uniqueness prevents duplicate grant even with different keys.
- Resolver reads are repeatable against reported source/policy/version snapshot; they do not use command idempotency.

## 29. Concurrency

- Concurrent create/create yields at most one active HouseholdAccessGrant for the OwnershipRight.
- Grant/revoke races resolve by expected version; stale loser cannot resurrect a revoked grant.
- Membership revoke/entitlement resolve race uses monotonic authorization/revocation version; stale access cannot win after committed revoke.
- One source change does not overwrite independent source state.

## 30. API mapping

- Existing `GET /v1/entitlements` is a partial generic list.
- Missing: ownership detail, grant create/delete, effective entitlement and source detail boundaries.
- No current API cleanly separates OwnershipRight from HouseholdAccessGrant.
- Phase 1 records the gap only; it does not modify OpenAPI.

## 31. Event mapping

- Existing Identity events: `MembershipChanged`, `HouseholdChanged`, `ChildProfileChanged` can trigger reevaluation.
- Missing candidates: `HouseholdAccessGranted`, `HouseholdAccessRevoked`, `EntitlementGranted`, `EntitlementExpired`.
- Event names/payloads remain gap inputs, not published contracts in Phase 1.

## 32. Error mapping

- `OWNERSHIP_NOT_FOUND`
- `OWNERSHIP_SUSPENDED`
- `ENTITLEMENT_NOT_FOUND`
- `ENTITLEMENT_EXPIRED`
- `ENTITLEMENT_SOURCE_UNAVAILABLE`
- `HOUSEHOLD_ACCESS_DENIED`
- `HOUSEHOLD_GRANT_CONFLICT`
- `FAMILY_CHILD_SCOPE_INVALID`
- `RECENT_AUTH_REQUIRED`
- `STALE_RESOURCE_VERSION`
- `IDEMPOTENCY_KEY_REUSED`
- `AUDIT_WRITE_FAILED`

## 33. Recovery

- Refresh source/grant/membership versions after stale conflict.
- Retry transient mutation with the same idempotency intent.
- If one source becomes unavailable, re-resolve all other independent sources.
- Do not claim offline revocation completion; Phase 2 defines signed license refresh/revocation behavior.
- Cross-scope denial routes to safe exit/support without confirming the resource.

## 34. Telemetry

Allow result availability, source-category set, policy/version, denial category allowlist, latency and correlation reference. Prohibit owner identity exposed to other members, raw child fields, payment/activation secret, exact risk signal and cross-Household identifiers in product analytics.

## 35. NFR

- Deterministic and explainable source resolution.
- Deny-by-default with least privilege.
- Revocation-version monotonicity.
- Atomic and idempotent grant mutation.
- Independent source preservation.
- Privacy-preserving cross-scope behavior.
- Versioned future contracts/cache invalidation.

## 36. Gherkin scenarios

Planned for Phase 6:

- owner grants access without transferring ownership;
- active member/child scope resolves access;
- membership revoke removes member access but preserves ownership;
- grant revoke removes dependent access;
- concurrent create/revoke and stale version;
- two sources active, one expires and access remains;
- audit failure rolls back grant mutation.

No `.feature` file is created in Phase 1.

## 37. Negative-security scenarios

- Caregiver attempts grant mutation.
- Co-admin acts before policy approval.
- Forged Household/ChildProfile ID.
- Revoked member uses stale cache/version.
- Agent/Support direct grant.
- Cross-Household entitlement enumeration.
- Device identity used as ownership proof.
- Audit bypass or stale grant resurrection.

## 38. Dependencies

- Identity/Household membership, child scope, device and authorization versions.
- OwnershipRight lifecycle in `OE-SF-001`.
- Pack activation in `OE-SF-002`.
- Offline license behavior in Phase 2.
- Security authorization/audit dependency and Owner Decisions.

## 39. Owner Decisions

- `OD-014`: `APPROVED 2026-07-20` — adult PersonAccount is the consumer owner; Household is an access target.
- `OE-ODG-003`: `APPROVED 2026-07-20` — at most one active HouseholdAccessGrant and no silent auto-grant.
- `OE-ODG-008`: Co-admin grant/revoke authority.
- `OE-ODG-009`: `APPROVED 2026-07-20` — source-specific merge matrix with scoped safety deny.
- `OE-ODG-010`: entitlement-specific recent-auth purposes.
- `OD-016`: offline effective-access duration in Phase 2.

## 40. Traceability

`CAP-06 → ENT-001 → UC-ENT-001/OE-SF-003 → BR-GRANT-*/BR-ENT-* → HOUSEHOLD_ACCESS_GRANT transitions → grant/entitlement errors → TR-OE-P1-003`.

## 41. Definition of Ready

- OwnershipRight, AccessGrant, Membership and Effective Entitlement are distinct.
- Actor/resource/child/device scopes are explicit.
- Grant state/error/decision rows exist.
- Resolver multiple-source and revocation behavior is reviewable.
- Offline and subscription details remain deferred.

## 42. Definition of Done

- Grant mutations cannot transfer or delete OwnershipRight implicitly.
- Membership revoke behavior preserves ownership and denies stale access.
- Effective Entitlement is explainable and source-aware.
- All product decisions are approved/signed-provisional; contract and P0 visual evidence are linked without granting runtime implementation authority.
