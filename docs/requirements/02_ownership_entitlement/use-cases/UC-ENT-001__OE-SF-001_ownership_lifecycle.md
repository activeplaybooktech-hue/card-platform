# UC-ENT-001 / OE-SF-001 — OwnershipRight lifecycle

## 1. Document metadata

- Status: `APPROVED`
- Baseline: `OWNERSHIP-ENTITLEMENT-1.0`
- Phase: `PHASE_1`
- Priority: `P0`
- Last updated: `2026-07-21`
- Production implementation: `NOT AUTHORIZED`

## 2. Capability ID

`CAP-06` — Quyền sở hữu và quyền thụ hưởng.

## 3. Feature ID

`ENT-001` — Claim gói và vòng đời quyền sở hữu.

## 4. Use Case ID

- Canonical Use Case: `UC-ENT-001`
- Specification Subflow: `OE-SF-001`
- Subflow title: `OwnershipRight lifecycle`

Subflow ID không phải canonical Use Case ID mới.

## 5. Module owner

- Primary: `MOD-ENT`
- Dependencies: `MOD-IAM; MOD-COMMERCE; MOD-PHYSICAL; MOD-AUDIT`
- Accountable requirement owner: `Product Owner signed 2026-07-21; Entitlement Domain Owner release review pending`

## 6. Primary and secondary actors

- Primary: `ADULT_AUTHENTICATED` acting for the OwnershipRight whose `owner_person_account_id` equals the server-derived caller PersonAccount. `R-OWNER` remains a Household role and is not ownership proof.
- Secondary: verified commerce fulfillment service, pack activation workflow, `R-SUPPORT` through controlled dispute workflow, `MOD-AUDIT` outbox publisher.
- Explicitly not actors: ChildProfile, public scanner, caregiver, AI Agent and client-provided role claims.

## 7. Business goal

Tạo và giải thích một OwnershipRight duy nhất, có provenance và audit, cho đúng PersonAccount sau một nguồn cấp quyền đáng tin cậy; giữ ownership độc lập với Household membership và subscription.

## 8. Trigger

- Verified purchase/fulfillment source yêu cầu cấp ownership.
- Pack activation đã vượt các guard của `OE-SF-002`.
- Người sở hữu mở truy vấn ownership detail hoặc source provenance.
- Membership/Household thay đổi yêu cầu re-evaluate access nhưng không thay đổi owner.

## 9. Preconditions

- Adult PersonAccount tồn tại và không bị backend deny.
- Source type được allowlist và source reference có thể xác minh.
- Command mutation có idempotency/correlation context.
- Authorization, recent-auth và resource version guard áp dụng theo command.
- Không dùng Public Card ID, device possession hoặc Household role làm proof of ownership.

## 10. Success postconditions

- Tồn tại đúng một OwnershipRight cho business source và owner PersonAccount tương ứng.
- OwnershipRight có stable ID, provenance, state/version và ledger entry.
- Audit và outbox evidence đã commit cùng business mutation.
- Nếu source đã được xử lý trước đó với cùng intent, trả lại kết quả đã commit mà không tạo duplicate.
- Không silent auto-grant HouseholdAccessGrant. Grant ban đầu chỉ được tạo khi adult owner xác nhận rõ một target Household hợp lệ và không có active grant khác.

## 11. Minimum guarantee on failure

- Không tạo partial OwnershipRight, ledger hoặc outbox.
- Không đổi Household membership hoặc subscription.
- Không lộ resource, owner hoặc source thuộc account khác.
- Retry an toàn bằng cùng idempotency intent.

## 12. In scope

- Logical OwnershipRight creation/query.
- Provenance và source categorization.
- Idempotent duplicate handling.
- Household leave/membership revocation không làm mất ownership.
- Audit, privacy, authorization và concurrency requirements.

## 13. Out of scope

- Transfer, mandatory remedy, chargeback, recall compensation và account deletion resolution.
- Subscription, gift và offline license lifecycle.
- Database schema, API implementation, migration/RLS hoặc visual output.

## 14. Main flow

1. Receive trusted source reference and target PersonAccount from an authorized server-side workflow.
2. Authenticate service/adult actor and resolve canonical permission.
3. Validate source type, source integrity, target account and expected resource version when applicable.
4. Resolve idempotency record and lock/compare the unique business source.
5. Search for an existing OwnershipRight by unique source identity.
6. If absent, create OwnershipRight in the allowed initial state with immutable owner/source provenance.
7. Append an EntitlementLedgerEntry describing creation without secret or sensitive provider payload.
8. Append audit/outbox records in the same transaction.
9. Commit and return a minimal projection with ownership ID, source category, state and permitted actions.
10. Effective Household access is evaluated separately by `OE-SF-003`.

## 15. Alternative flows

- Existing same ownership/same intent: return the committed result as idempotent success.
- Existing source bound to same account but projection is stale: return current version and source status.
- Physical pack source: delegate validation and atomic claim to `OE-SF-002`.
- Owner leaves Household: retain OwnershipRight; stop only access derived from revoked membership/grant.
- Multiple entitlement sources: preserve each source; resolver must not collapse provenance.

## 16. Exception flows

- Source invalid/untrusted: reject without confirming another owner exists.
- Source already bound to a different account: generic conflict/dispute outcome; no claimant identity.
- Target account unavailable/suspended: fail closed and preserve source state unless a separate approved workflow applies.
- Stale version or concurrent mutation: return conflict/current version; no partial effect.
- Audit/outbox failure: rollback business mutation.
- Agent/support direct-grant attempt: deny and audit the denial.

## 17. Business Rules

- `BR-OWN-001..012` in module Business Rules.
- Key inherited rules: `BR-ENT-001`, `BR-ENT-003`, `BR-ENT-005`, `BR-ENT-006`, `BR-SEC-003`.
- Consumer ownership principal: `OD-014` được Product Owner phê duyệt ngày `2026-07-20`; adult PersonAccount giữ OwnershipRight, Household chỉ nhận access grant. B2B/school chưa được quyết định.

## 18. Field validations

- IDs are opaque and valid for their declared resource type.
- Source type belongs to an allowlist; unknown types deny.
- Source reference is non-empty, server-verifiable and never a raw activation secret.
- Target PersonAccount is an adult account, not ChildProfile.
- Expected version is required for state-changing updates after creation.
- Free-text reason is not copied to ledger/audit without allowlisting/redaction.

## 19. Authorization

- Enforcement point: Core API/server-side workflow.
- Only allowlisted fulfillment/activation workflows may create ownership.
- `ADULT_AUTHENTICATED` may read a permitted OwnershipRight projection only when its owner PersonAccount equals the server-derived caller; Household role does not satisfy this guard.
- Household roles do not grant creation permission merely because they belong to a Household.
- `R-AGENT`, `R-CAREGIVER`, ChildProfile and public actors are denied.
- Support uses a separate proposal/approval workflow; Phase 1 authorizes no direct override.

## 20. Recent-auth requirement

- Reading an ordinary ownership list may use the current authenticated session subject to policy.
- Pack activation requires recent authentication as specified by `OE-SF-002`.
- Transfer, account recovery and sensitive adjustments are Phase 2 and require their own approved TTL/purpose.
- TTL is server-side and never hard-coded in the client.

## 21. Rate limit and risk control

- Read and mutation boundaries use versioned server-side rate/risk policy.
- Unknown or high-risk source patterns fail closed or enter a separately approved review path.
- Risk thresholds and signals are not exposed to the client. The signed threshold/action matrix applies server-side; any future customer-visible change requires a new versioned Product Owner decision.

## 22. Privacy

- Return only owner-visible provenance and source category.
- Never reveal another claimant's identity, Household, contact data, exact claim time or device.
- Do not expose provider payload, payment secret, HMAC/digest, raw risk signal or internal notes.
- Retention/pseudonymization during account deletion remains `OD-042`.

## 23. Audit

Audit records actor/service, command, source category/reference, ownership ID, target account opaque ID, before/after state, outcome, policy/resource versions, idempotency reference and correlation ID. It excludes activation secret, payment credential, child data and unrestricted free text.

## 24. UI screens and states

Phase 1 creates no UI artefact. Existing catalogue references are `F-045` Ownership Center and `F-025` pack/ownership detail. Screen Requirement, 15-state matrix, prototype, PNG and manifest are deferred to the approved visual batch. Human visual approval remains `PENDING`.

## 25. Data read/write

- Read: PersonAccount status, trusted source, existing ownership uniqueness, current ownership state/version and policy version.
- Write: OwnershipRight, EntitlementLedgerEntry, audit/outbox and idempotency outcome.
- No database schema or table name is prescribed by this requirement.
- HouseholdMembership is read only for access context; it is not written by ownership creation.

## 26. Transaction boundary

OwnershipRight create/update, uniqueness enforcement, ledger entry, audit, outbox and idempotency result commit in one critical transaction. A failure in mandatory evidence rolls back the entire mutation.

## 27. Locking

- Use database-enforced uniqueness and row/advisory lock or compare-and-set appropriate to the future implementation.
- Lock key is the stable business source identity, not a client-supplied display value.
- Exact database mechanism is an implementation decision and not defined here.

## 28. Idempotency

- Same key + same actor/command/resource/normalized intent returns the original committed outcome.
- Same key + different intent returns `IDEMPOTENCY_KEY_REUSED`.
- Business uniqueness prevents duplicates even if clients mistakenly use different keys.
- Failed/uncommitted attempts do not return false success.

## 29. Concurrency

- Concurrent create requests for one source produce exactly one OwnershipRight.
- Losers receive the existing committed outcome when the intent/account matches, otherwise a privacy-preserving conflict.
- Stale expected-version updates fail without overwriting the winner.

## 30. API mapping

- Existing `GET /v1/entitlements` is partial and uses a generic schema.
- No canonical ownership center/detail endpoint exists.
- Existing `POST /v1/packs/activate` maps to `OE-SF-002`, not to generic direct ownership creation.
- Phase 1 documents gaps only and does not modify OpenAPI.

## 31. Event mapping

- Existing: `PackActivated` for physical activation, with limited payload.
- Missing candidate: `OwnershipCreated`.
- Missing candidate: ownership lifecycle events for future Phase 2.
- Candidate names are Event Matrix inputs for a later phase, not published schemas.

## 32. Error mapping

- `OWNERSHIP_NOT_FOUND`
- `OWNERSHIP_SUSPENDED`
- `OWNERSHIP_SOURCE_CONFLICT`
- `OWNERSHIP_ALREADY_EXISTS`
- `RECENT_AUTH_REQUIRED`
- `SERVICE_PERMISSION_DENIED`
- `STALE_RESOURCE_VERSION`
- `IDEMPOTENCY_KEY_REUSED`
- `AUDIT_WRITE_FAILED`

User messages never disclose another owner or internal state code.

## 33. Recovery

- Retry transient failures with the same idempotency intent.
- Refresh the current version after stale conflict.
- Route a cross-account source conflict to a privacy-preserving dispute workflow.
- Lost-account recovery and account deletion are not solved by reassigning ownership directly; they remain controlled dependencies.

## 34. Telemetry

Allow operational outcome category, duration, source category, policy version and correlation reference. Prohibit person contact data, raw provider payload, activation secret/digest, child data and another claimant's information. Product analytics remain subject to consent decisions.

## 35. NFR

- Atomic, idempotent and concurrency-safe.
- Deny-by-default and privacy-preserving.
- Append-only audit/ledger.
- Retryable without duplicate rights.
- Source provenance immutable and queryable by authorized actors.
- Versioned future contracts with compatibility analysis.

## 36. Gherkin scenarios

Planned for Phase 6:

- verified source creates one ownership;
- duplicate retry returns one ownership;
- concurrent create yields one winner;
- Household leave preserves ownership;
- membership revoke removes access but not ownership;
- multiple sources retain provenance;
- audit failure rolls back creation.

No `.feature` file is created in Phase 1.

## 37. Negative-security scenarios

- ChildProfile attempts ownership creation.
- Caregiver or Agent attempts direct grant.
- Forged Household role or client account ID.
- Public Card ID used as ownership proof.
- Cross-account source conflict enumeration.
- Audit bypass or stale-version overwrite.

## 38. Dependencies

- `IDENTITY-HOUSEHOLD-1.1` PersonAccount/Household boundaries.
- Security authorization and audit dependency contract.
- Commerce verified fulfillment for digital purchase.
- Physical activation subflow for pack claim.
- Owner Decision Register, especially `OD-014`, `OD-042` and ODG-003.

## 39. Owner Decisions

- `OD-014; ODG-003`: formal consumer/B2B ownership principal.
- `OD-042`: deletion, pseudonymization and transfer relationship.
- `OE-ODG-001`: digital core grant timing.
- `OE-ODG-002`: B2B/school exception and migration.
- `OE-ODG-006`: durable ownership/ledger retention.

All listed decisions are approved or signed-provisional in the authoritative module register; release co-sign gates remain explicit.

## 40. Traceability

`CAP-06 → ENT-001 → UC-ENT-001/OE-SF-001 → BR-OWN-* → OWNERSHIP_RIGHT state machine → module errors → TR-OE-P1-001`.

Target file: `docs/traceability/Ownership_Entitlement_Traceability.csv`.

## 41. Definition of Ready

- Domain model distinction and source vocabulary are reviewable.
- Approved/provisional decisions and transition guards are explicit.
- Business rule, error and state rows exist.
- Authorization/audit dependencies are linked.
- Versioned contract candidate and compatibility boundary are linked.

## 42. Definition of Done

- Phase 1 document passes UTF-8 and traceability checks.
- OwnershipRight is never conflated with Household, Membership or AccessGrant.
- Idempotency, concurrency, privacy and audit failure paths are specified.
- Gherkin, contract candidate and P0 visual evidence are present; runtime/data implementation remains a separate release task.
