# UC-ENT-001 / OE-SF-005 — Gift lifecycle

## 1. Document metadata

- Status: `APPROVED`; baseline `OWNERSHIP-ENTITLEMENT-1.0`; Phase 2; runtime/visual non-P0 implementation remains a separate implementation scope.

## 2. Capability ID

`CAP-05; CAP-06; CAP-07`.

## 3. Feature ID

`ENT-001`; Gift feature decomposition is not canonicalized separately.

## 4. Use Case ID

Canonical `UC-ENT-001`; Subflow `OE-SF-005`.

## 5. Module owner

`MOD-ENT` with `MOD-COMMERCE`, `MOD-PHYSICAL`, `MOD-IAM`, `MOD-AUDIT`.

## 6. Primary and secondary actors

Purchaser adult and recipient adult are primary at different steps; verified Commerce, entitlement service and Support intake are secondary. ChildProfile/Agent cannot claim.

## 7. Business goal

Cho phép mua và nhận quà mà recipient nhận ownership bằng PersonAccount riêng, trong khi purchaser không xem dữ liệu Household của recipient.

## 8. Trigger

Gift-mode purchase, invitation creation, recipient claim, invitation revoke/expire or exposed-secret dispute.

## 9. Preconditions

Verified gift source; purchaser authorized for setup; recipient adult authenticated for claim; gift/pack not claimed/recalled; idempotency/correlation available.

## 10. Success postconditions

Exactly one recipient claim/OwnershipRight, immutable gift provenance, no purchaser access to recipient Household, and atomic ledger/audit/outbox.

## 11. Minimum guarantee on failure

Gift remains in a deterministic unclaimed/expired/revoked state; no partial recipient ownership; no recipient/claimant disclosure.

## 12. In scope

Gift setup, GIFT_UNCLAIMED, invitation/claim, recipient privacy, duplicate claim, expiry/revoke and exposed-secret intake.

## 13. Out of scope

Delivery channels, physical replacement, future non-P0 UI/visual and production provider/API/data implementation. Gift claim expiry is 30 days under OE-ODG-015.

## 14. Main flow

1. Purchaser selects gift mode before fulfillment.
2. Verified Commerce creates a gift source without purchaser auto-claim.
3. System creates purpose-bound invitation/reference without exposing private credential.
4. Recipient adult authenticates and submits claim intent.
5. Backend validates gift state, recipient binding/policy, pack recall and idempotency.
6. Lock gift/pack source and create recipient OwnershipRight atomically.
7. Mark GiftClaim/PACK claimed; append ledger, audit and outbox.
8. Return recipient own-scope result and purchaser privacy-safe delivery status.

## 15. Alternative flows

Physical secret is the claim instrument; invitation is revoked before claim; purchaser retries setup; recipient retries after timeout; gift remains unclaimed until approved expiry.

## 16. Exception flows

Already claimed, expired, revoked, recalled, exposed secret, wrong recipient binding, concurrent recipients, audit failure and ChildProfile/Agent claim all fail safely.

## 17. Business Rules

`BR-GIFT-001..008`, `BR-ACT-003..015`, `BR-OWN-001..012`, `BR-ENT-007`.

## 18. Field validations

Opaque gift/source/recipient references; recipient adult account; purpose-bound single-use invitation; no raw secret in URL/message/log; optional contact use requires approved privacy/retention.

## 19. Authorization

Purchaser manages only unclaimed gift controls allowed by policy; recipient claims own invitation; neither sees the other's Household; Support cannot direct-claim; Agent denied.

## 20. Recent-auth requirement

Recipient claim and purchaser revoke use the signed server-side recent-auth purpose; the claim expires after 30 days and the client cannot select a TTL.

## 21. Rate limit and risk control

Invitation/claim attempts are rate-limited and replay-protected; exposed-secret pattern may require review without revealing recipient data.

## 22. Privacy

Purchaser cannot see recipient Household, members, ChildProfiles, devices, entitlements or exact use; recipient need not expose these to purchaser. Claim conflicts remain generic.

## 23. Audit

Record opaque purchaser/recipient/gift/source IDs, action, state, outcome and evidence refs; do not record secret, contact content or cross-Household data.

## 24. UI screens and states

Gift Setup and Gift Claim are outside the approved P0 visual batch. A future screen-scope task must assign canonical Screen IDs before creating visual evidence; this is a planned non-P0 scope, not an open P0 decision.

## 25. Data read/write

Read verified order/gift/pack/recipient binding; write GiftClaim, recipient OwnershipRight, gift/pack state, ledger, audit/outbox and idempotency outcome. No schema prescribed.

## 26. Transaction boundary

Recipient claim, source consumption, ownership creation, approved grant if any, ledger, audit, outbox and idempotency outcome commit atomically.

## 27. Locking

Serialize by GiftClaim/PackInstance source identity; one recipient wins. Database mechanism deferred.

## 28. Idempotency

Same purchaser setup or recipient claim returns original outcome; different recipient/intent with reused key conflicts; business uniqueness prevents duplicate claim.

## 29. Concurrency

Concurrent recipient claims yield one winner; losers receive generic already-claimed response without winner identity.

## 30. API mapping

Missing gift setup/status/claim/revoke boundaries. Existing activation endpoint is insufficient for invitation privacy and recipient binding.

## 31. Event mapping

Candidates: `GiftPrepared`, `GiftClaimed`, `GiftExpired`, `GiftRevoked`; none published in Phase 2.

## 32. Error mapping

`GIFT_NOT_FOUND`, `GIFT_ALREADY_CLAIMED`, `GIFT_EXPIRED`, `GIFT_REVOKED`, `GIFT_RECIPIENT_MISMATCH`, `PACK_RECALLED`, `PACK_CLAIM_CONFLICT`, `RECENT_AUTH_REQUIRED`, `AUDIT_WRITE_FAILED`.

## 33. Recovery

Retry same intent; refresh gift status; exposed-secret case routes to privacy-safe support; no direct reassignment or claimant disclosure.

## 34. Telemetry

Allow gift state/outcome/channel category and correlation; prohibit contact content, secret, recipient Household or cross-account behavior.

## 35. NFR

Single recipient, atomic claim, non-enumeration, privacy separation, replay protection and immutable provenance.

## 36. Gherkin scenarios

Planned Phase 6: gift setup, unclaimed, recipient claim, duplicate/concurrent claim, expiry/revoke, recalled pack, exposed secret and privacy assertions.

## 37. Negative-security scenarios

Purchaser queries recipient Household, forged recipient, ChildProfile claim, secret in notification/log, Agent claim, invitation replay and cross-account enumeration.

## 38. Dependencies

Commerce gift mode, activation/ownership, Transfer/Mandatory Remedy/Recall/Support subflows and privacy decisions.

## 39. Owner Decisions

`OE-ODG-015` gift expiry/revoke; `OE-ODG-003` initial Household grant; `OE-ODG-007` dispute proof; mandatory-remedy after claim. Gift visual remains a non-P0 future screen catalogue task.

## 40. Traceability

`CAP-05/CAP-06 → ENT-001 → UC-ENT-001/OE-SF-005 → BR-GIFT-* → GIFT_CLAIM/PACK_INSTANCE → TR-OE-P2-005`.

## 41. Definition of Ready

Privacy boundary, claim actor, states/errors/recovery and signed expiry/mandatory-remedy decisions are explicit.

## 42. Definition of Done

Gift has validated Gherkin, creates at most one recipient ownership and never exposes recipient Household; runtime and non-P0 visual work require separate tasks.
