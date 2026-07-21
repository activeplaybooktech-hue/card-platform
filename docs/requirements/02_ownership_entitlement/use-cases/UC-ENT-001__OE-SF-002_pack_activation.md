# UC-ENT-001 / OE-SF-002 — Physical pack activation

## 1. Document metadata

- Status: `APPROVED`
- Baseline: `OWNERSHIP-ENTITLEMENT-1.0`
- Phase: `PHASE_1`
- Priority: `P0`
- Last updated: `2026-07-21`
- Visual scope: `P0_BATCH_A_COMPLETE_PENDING_HUMAN_REVIEW`
- Production implementation: `NOT AUTHORIZED`

## 2. Capability ID

`CAP-06; CAP-07` — Ownership/entitlement và định danh pack vật lý.

## 3. Feature ID

`ENT-001` — Claim gói và vòng đời quyền sở hữu.

## 4. Use Case ID

- Canonical Use Case: `UC-ENT-001`
- Specification Subflow: `OE-SF-002`
- Subflow title: `Physical pack activation`

## 5. Module owner

- Primary business owner: `MOD-ENT`
- Pack identity/provenance dependency: `MOD-PHYSICAL`
- Security/audit dependencies: `MOD-IAM; MOD-AUDIT`
- Accountable requirement owner: `Product Owner signed 2026-07-21; Entitlement Domain Owner release review pending`

## 6. Primary and secondary actors

- Primary: `ADULT_AUTHENTICATED`; claimant PersonAccount is derived from the authenticated server context. Household `R-OWNER` role is not required and is not ownership proof.
- Secondary: activation service identity, entitlement transaction service, audit/outbox publisher and controlled Support dispute workflow.
- Denied: ChildProfile, caregiver, public actor, AI Agent and unallowlisted service identity.

## 7. Business goal

Cho phép một adult PersonAccount claim đúng một PackInstance bằng Private Pack Activation Secret một lần, tạo OwnershipRight idempotently và không để Public Card ID, replay, race hoặc privacy leak cấp quyền sai.

## 8. Trigger

- Adult mở activation flow và gửi secret quét/nhập tay.
- Client retry sau timeout hoặc mất response.
- Hệ thống nhận hai hoặc nhiều claim gần như đồng thời.
- Người dùng cần dispute vì nhận generic already-claimed outcome.

## 9. Preconditions

- Adult đã authenticated và đáp ứng recent-auth policy server-side.
- Command có `Idempotency-Key` và `X-Correlation-ID`.
- Credential được phát hành cho một PackInstance và server có thể verify bằng HMAC/hash.
- Pack/edition/batch state có thể được kiểm tra.
- Không lưu camera frame mặc định; Phase 1 không tạo camera UI.

## 10. Success postconditions

- Credential được consumed đúng một lần.
- PackInstance ở state claimed tương ứng và gắn claimant ownership reference theo policy.
- Tồn tại đúng một OwnershipRight cho claimant/source.
- Initial HouseholdAccessGrant chỉ tồn tại nếu grant target/policy đã được duyệt.
- Ledger, audit, outbox và idempotency outcome cùng commit.
- Response không chứa secret, digest hoặc dữ liệu claimant khác.

## 11. Minimum guarantee on failure

- Credential và PackInstance không rơi vào trạng thái nửa claimed.
- Không có partial OwnershipRight, grant, ledger hoặc event.
- Không echo secret hoặc tiết lộ pack đã thuộc về ai.
- Retry có thể xác định committed outcome bằng idempotency/status boundary tương lai.

## 12. In scope

- Secret scanning/manual-input semantics ở mức requirement.
- Public Card ID confusion.
- Valid, invalid, revoked, expired, recalled và claimed secret outcomes.
- Same-account replay, cross-account conflict, race, timeout-after-commit và rollback.
- Dispute initiation requirements, không phải support resolution implementation.

## 13. Out of scope

- Camera prototype/screenshot và permission UX evidence.
- Transfer, gift, replacement, mandatory remedy, recall compensation và support adjustment approval.
- API/OpenAPI, schema, migration, RLS hoặc production implementation.

## 14. Main flow

1. Adult submits the activation intent after recent authentication.
2. Boundary validates command headers/context and normalizes the presented secret without logging it.
3. Apply server-side rate/risk controls.
4. Derive HMAC/hash with the approved key/algorithm version and locate the credential safely.
5. Acquire a lock or atomic compare-and-set guard on credential/PackInstance.
6. Verify credential active, unconsumed, bound to the PackInstance and permitted for claim.
7. Verify PackInstance, edition and batch are not recalled, revoked, retired or otherwise ineligible.
8. Resolve idempotency and existing claim/ownership uniqueness.
9. Create the OwnershipRight for the authenticated PersonAccount or reuse the matching committed ownership.
10. Create an initial HouseholdAccessGrant only when target/policy is approved; otherwise keep ownership independent.
11. Mark credential consumed and PackInstance claimed.
12. Append ledger, audit, outbox and idempotency outcome in the same transaction.
13. Commit and return a minimal ownership/access summary.

## 15. Alternative flows

- Manual input instead of camera scan uses the same server command and validation.
- Public Card ID detected: reject as non-secret and explain that no ownership changed.
- Same account/same pack already committed: return stable idempotent success/already-self projection.
- Client timed out after commit: retry/status lookup returns the committed outcome.
- Valid claim without approved Household grant target: create ownership only; access-grant action remains separate.

## 16. Exception flows

- Unknown/invalid secret: generic invalid response; no account/resource enumeration.
- Revoked/expired credential: reject; exact expiry/revocation product policy remains a gap.
- Claimed by another account: generic claimed/dispute response with no claimant details.
- Recalled pack/edition/batch: reject activation and preserve evidence.
- Concurrent claim: exactly one commit; all losers get stable privacy-preserving outcome.
- Audit/outbox/database failure: rollback all claim effects.
- Risk/rate threshold exceeded: retry-later or controlled review outcome without exposing thresholds.

## 17. Business Rules

- `BR-ACT-001..016` in Phase 1 Business Rules.
- Related canonical rules: `BR-ENT-001`, `BR-ENT-002`, `BR-ENT-005`, `BR-PHY-005`, `BR-SEC-003`, `BR-OBS-002`.

## 18. Field validations

- Secret is treated as sensitive opaque input; accepted display normalization must not reduce entropy.
- Secret minimum entropy is 128-bit according to the current anti-sharing source.
- Public Card ID pattern is not accepted as an activation credential.
- Account/Household IDs supplied by a client cannot override authenticated/resource context.
- Idempotency and correlation headers are mandatory for the command.
- No raw secret is allowed in URL, query string, analytics field, audit record or support attachment.

## 19. Authorization

- Core API/server boundary authorizes the authenticated adult and resource context.
- Pack activation permission is not granted by possession of a Public Card ID or HouseholdMembership alone.
- `R-AGENT`, `R-CAREGIVER`, ChildProfile and public identities are denied.
- Support cannot call a direct grant path; dispute/recovery uses a separate controlled workflow.
- Break-glass cannot grant ownership.

## 20. Recent-auth requirement

- Claim requires recent authentication checked server-side.
- Approved Identity baseline gives 15 minutes for pack activation, but entitlement FRS records the policy reference rather than hard-coding a client timer.
- Risk event, recovered account or new device may require immediate step-up independent of elapsed TTL.
- Failed/replayed step-up does not consume the activation credential.

## 21. Rate limit and risk control

- Rate-limit per appropriate combination of account, device, network signal and credential digest bucket without exposing raw values.
- Use uniform error timing/message where practical to reduce enumeration.
- Repeated invalid attempts, credential stuffing, abnormal concurrent claim and device anomaly produce security telemetry/audit.
- Exact threshold/action matrix is server-side under OE-ODG-005. Any future customer-visible change requires a new versioned Product Owner decision and must not reveal risk signals.

## 22. Privacy

- Another claimant's identity, Household, contact data, device, order or exact claim timestamp is never disclosed.
- Claim dispute receives an opaque case/reference and safe proof guidance only.
- Camera frames are not persisted by default.
- Secret/digest and internal fraud signals are excluded from logs, analytics and screenshots.
- Support proof collection/retention belongs to Phase 2 and Privacy decisions.

## 23. Audit

Record opaque actor/account, command, credential ID or safe digest reference, PackInstance, before/after state, outcome/reason category, policy/version, idempotency/correlation refs and dispute reference if created. Never record plaintext secret, claimant contact data or unrestricted proof content.

## 24. UI screens and states

Phase 1 creates no screen files. Future Batch A maps to `F-018..F-023`, including intro, scan, manual entry, verifying, success, public-ID error, invalid, already-self, claimed-other, recalled and dispute states. All visual evidence remains `NOT_STARTED`/`PENDING_HUMAN_REVIEW`.

## 25. Data read/write

- Read: adult account/auth context, credential digest record, PackInstance/edition/batch state, existing claim/ownership, policy and idempotency records.
- Write: credential consumed state, PackInstance claim state, OwnershipRight, optional approved grant, ledger, audit, outbox and idempotency outcome.
- No final table/schema design is prescribed.

## 26. Transaction boundary

Credential consumption, PackInstance claim, OwnershipRight creation/reuse linkage, approved initial grant, ledger, audit, outbox and idempotency outcome are one critical transaction. Mandatory evidence failure rolls everything back.

## 27. Locking

- Lock/compare-and-set uses credential or PackInstance stable identity.
- Database uniqueness must prevent more than one terminal successful claim.
- Lock acquisition order must be deterministic to reduce deadlock.
- Exact SQL/locking implementation is outside this BA task.

## 28. Idempotency

- Same key and normalized intent returns original result.
- Different intent with reused key returns `IDEMPOTENCY_KEY_REUSED`.
- Same account/source with a new key still resolves to one OwnershipRight by business uniqueness.
- Timeout-after-commit is recoverable without a second event or grant.

## 29. Concurrency

- At most one claimant transaction wins for one credential/PackInstance.
- A same-account concurrent request may receive the winner's committed result.
- A different-account loser receives generic conflict/dispute guidance.
- No response reveals which request won beyond the requesting account's own committed result.

## 30. API mapping

- Existing partial endpoint: `POST /v1/packs/activate`.
- Gaps: activation status, activation help and claim dispute boundaries.
- Current request permits caller-supplied `account_id`; future contract must bind claimant to authenticated context and is an API gap, not a Phase 1 change.
- Phase 1 does not modify OpenAPI.

## 31. Event mapping

- Existing: `PackActivated`, currently limited to pack/account/entitlement IDs.
- Gap: event contract does not distinguish OwnershipRight and HouseholdAccessGrant or include safe source/version context.
- Candidate: `PackActivationDisputed` for a later Event Matrix/schema task.
- No event schema is created in Phase 1.

## 32. Error mapping

- `ACTIVATION_SECRET_INVALID`
- `ACTIVATION_SECRET_ALREADY_CLAIMED`
- `ACTIVATION_ALREADY_CLAIMED_BY_SELF`
- `PUBLIC_CARD_ID_NOT_ACTIVATION_SECRET`
- `PACK_RECALLED`
- `PACK_NOT_ELIGIBLE`
- `PACK_CLAIM_CONFLICT`
- `PACK_CLAIM_TIMEOUT`
- `RECENT_AUTH_REQUIRED`
- `RATE_LIMITED`
- `CLAIM_DISPUTE_REQUIRED`
- `AUDIT_WRITE_FAILED`

## 33. Recovery

- Retry same intent after transport timeout.
- Query a future activation-status boundary using safe request/claim reference.
- Open dispute without sending the secret through chat or exposing another owner.
- Audit failure or uncommitted transaction returns clear “chưa có quyền nào thay đổi” semantics.
- Proof-of-purchase recovery belongs to Phase 2 Support Adjustment.

## 34. Telemetry

Allow outcome category, latency, input channel category, policy version, retry/concurrency category and correlation reference. Prohibit secret, digest, full Public Card ID, claimant identity, proof document and child data. Security signals use restricted operational channels, not product analytics.

## 35. NFR

- Exactly-once business effect under retries/races.
- Secret-safe processing and logging.
- Atomic commit with mandatory evidence.
- Uniform privacy-preserving errors.
- Bounded server-side rate policy.
- Observable correlation without sensitive payload.

## 36. Gherkin scenarios

Planned for Phase 6:

- valid unclaimed secret;
- public ID submitted;
- invalid/revoked/expired/recalled pack;
- already claimed by self/other;
- concurrent claim;
- timeout after commit;
- failure before commit/audit failure;
- dispute creation without claimant disclosure.

No `.feature` file is created in Phase 1.

## 37. Negative-security scenarios

- Brute-force/credential stuffing.
- Replay after successful claim.
- Forged account/Household ID.
- Direct service/Agent/support grant attempt.
- Secret in URL/log/analytics/support attachment.
- Public Card ID transformation attempt.
- Race intended to produce duplicate ownership.
- Claimant enumeration via error/timing.

## 38. Dependencies

- PersonAccount/recent-auth/device baseline from Identity & Household 1.1.
- Physical Pack ownership and anti-sharing requirements.
- OwnershipRight and AccessGrant subflows.
- Audit/outbox/security authorization dependency.
- Recall source and support proof policy in Phase 2.

## 39. Owner Decisions

- `OD-014; ODG-003`: formal ownership principal/exception.
- `OE-ODG-003`: number/target of automatic Household grants.
- `OE-ODG-004`: credential expiry/revocation and replacement behavior.
- `OE-ODG-005`: rate/risk thresholds and review action.
- `OE-ODG-007`: dispute proof/retention and support authority.

## 40. Traceability

`CAP-06/CAP-07 → ENT-001 → UC-ENT-001/OE-SF-002 → BR-ACT-* → PACK_INSTANCE/OWNERSHIP_RIGHT transitions → activation errors → TR-OE-P1-002`.

## 41. Definition of Ready

- Ownership/Household distinction is explicit.
- Secret, Public Card ID and PackInstance identifiers are distinguished.
- State/error/decision rows exist.
- Transaction/idempotency/concurrency and audit behavior are reviewable.
- No visual/API/data implementation is implied.

## 42. Definition of Done

- Every activation outcome in Phase 1 scope has deterministic minimum guarantee and privacy behavior.
- Race/replay/timeout/audit failure cannot create duplicate or partial rights in the requirement.
- Claimant identity and plaintext secret are prohibited across all evidence.
- Owner Decisions are approved/signed-provisional; later runtime workflows remain gated by contract publication and release review.
