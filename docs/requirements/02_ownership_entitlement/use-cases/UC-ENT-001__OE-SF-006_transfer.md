# UC-ENT-001 / OE-SF-006 — Ownership transfer

## 1. Document metadata

- Status `APPROVED`; baseline `OWNERSHIP-ENTITLEMENT-1.0`; Phase 2; runtime/non-P0 visual implementation remains a separate implementation scope.

## 2. Capability ID

`CAP-06; CAP-17`.

## 3. Feature ID

`ENT-001`.

## 4. Use Case ID

Canonical `UC-ENT-001`; Subflow `OE-SF-006`.

## 5. Module owner

`MOD-ENT` with `MOD-IAM`, `MOD-SUPPORT`, `MOD-AUDIT`, mandatory-remedy/Recall dependencies.

## 6. Primary and secondary actors

Current owner and recipient adult are primary; verified transfer workflow and independent Support/Security reviewers are secondary. Agent cannot act.

## 7. Business goal

Chuyển OwnershipRight có kiểm soát giữa hai PersonAccount mà không dùng Household grant làm chuyển quyền và không để hai owner active.

## 8. Trigger

Owner requests transfer, recipient accepts/rejects, token expires, owner cancels or a verified mandatory-remedy/dispute/recall case blocks the workflow.

## 9. Preconditions

Transfer is permitted by approved policy; current ownership active/eligible; both adults authenticated/recent-auth; recipient binding valid; no blocking case.

## 10. Success postconditions

Source owner right becomes transferred/retired according to approved model; recipient ownership is active; old grants/licenses revoked/replaced; ledger/audit/outbox atomic.

## 11. Minimum guarantee on failure

Current owner retains ownership; recipient gains none; no old grant/license is prematurely revoked; no identity leakage.

## 12. In scope

Request, verify, offer, accept, complete, cancel, reject, expire and conflict guards.

## 13. Out of scope

Whether transfer is allowed, proof matrix, cooling-off/count, legal succession/death, UI/visual and implementation.

## 14. Main flow

1. Current owner initiates with recent auth and recipient reference.
2. Backend verifies ownership, policy, version and conflict guards.
3. Create purpose-bound expiring OwnershipTransfer request.
4. Recipient authenticates, verifies target binding and accepts.
5. Workflow rechecks mandatory-remedy/dispute/recall cases and versions after any cooling-off.
6. Atomically transition source right, create/activate recipient right and revoke/replace old grants/licenses.
7. Append ledger, audit, outbox and idempotency outcomes.
8. Notify both parties with privacy-safe status.

## 15. Alternative flows

Owner cancels before completion; recipient rejects; offer expires; Support-assisted path uses independent approvals; retry returns current workflow state.

## 16. Exception flows

Transfer disabled, recipient same as source, stale owner, verified mandatory-remedy/dispute/recall pending, token replay, account recovery risk, audit failure or support/Agent direct transfer.

## 17. Business Rules

`BR-TRANSFER-001..010`, `BR-OWN-001..012`, `BR-GRANT-002`, `BR-ACT-016`.

## 18. Field validations

Opaque ownership/transfer/source/target IDs; source and target differ; target adult; purpose-bound single-use offer; expected versions; reason category allowlist.

## 19. Authorization

Only current owner initiates/cancels self-service; only bound recipient accepts/rejects; Support proposes through workflow; independent approval where required; Agent denied.

## 20. Recent-auth requirement

Both parties require transfer-specific recent auth; exact TTL/purpose is `OD-015/OE-ODG-010`; client does not hard-code.

## 21. Rate limit and risk control

Limit requests/recipient changes/replays server-side; new device/recovery/risk may force review; raw risk not exposed.

## 22. Privacy

Each participant sees only necessary counterpart/pack/status data; no Household, child, device, payment or other entitlement exposure.

## 23. Audit

Record requester/recipient opaque IDs, proof/approval references, states, guards, versions and outcomes; preserve source/recipient provenance; exclude raw documents/secrets.

## 24. UI screens and states

Future Visual Batch B uses `F-046` for initiate, pending, accept, cancel, expired and blocked states. Phase 2 creates no visual.

## 25. Data read/write

Read ownership, account eligibility, grants/licenses and blocking cases; write OwnershipTransfer, source/recipient rights, dependent revocations, ledger, audit/outbox and idempotency.

## 26. Transaction boundary

Final completion is one critical transaction across ownership swap/new right, old grant/license effects, ledger, audit, outbox and idempotency outcome.

## 27. Locking

Lock ownership and transfer request in deterministic order; unique pending transfer per ownership; target acceptance uses expected version.

## 28. Idempotency

Initiate/accept/cancel intents replay deterministically; completed transfer cannot duplicate recipient ownership or revocation events.

## 29. Concurrency

Accept/cancel/expire/mandatory-remedy/recall races use state/version guards; exactly one terminal outcome wins.

## 30. API mapping

Household Owner transfer APIs are not Pack OwnershipRight transfer. Missing ownership transfer request/status/accept/cancel boundaries.

## 31. Event mapping

Candidates: `OwnershipTransferRequested`, `OwnershipTransferAccepted`, `OwnershipTransferred`, `OwnershipTransferCancelled/Expired`; schemas missing.

## 32. Error mapping

`TRANSFER_NOT_ALLOWED`, `TRANSFER_EXPIRED`, `TRANSFER_RECIPIENT_MISMATCH`, `OWNERSHIP_TRANSFER_PENDING`, `MANDATORY_REMEDY_PENDING`, `PACK_RECALLED`, `RECENT_AUTH_REQUIRED`, `STALE_RESOURCE_VERSION`, `AUDIT_WRITE_FAILED`.

## 33. Recovery

Refresh current workflow; re-initiate after expiry if policy allows; preserve source ownership on failure; account-loss recovery uses separate verified support case.

## 34. Telemetry

Allow state/outcome/duration/risk-review category and correlation; prohibit raw proof, contact, Household/child/device details.

## 35. NFR

Atomic ownership handoff, single terminal outcome, dual-party intent, immutable provenance, revocation propagation and privacy.

## 36. Gherkin scenarios

Planned Phase 6: request/accept/complete, cancel, reject, expire, same-recipient invalid, concurrent accept/cancel, mandatory-remedy/recall block and audit rollback.

## 37. Negative-security scenarios

Forged recipient, stolen offer, replay, Support self-approval, Agent transfer, stale owner, cross-account enumeration and bypass old-license revoke.

## 38. Dependencies

Phase 1 ownership/grant, Offline License, mandatory remedy/Recall, Identity recent-auth/recovery, Support adjustment and audit.

## 39. Owner Decisions

`OD-015`, `OD-042`, `OE-ODG-014`, mandatory-remedy/recall conflict behavior, support dual approval.

## 40. Traceability

`CAP-06/CAP-17 → ENT-001 → UC-ENT-001/OE-SF-006 → BR-TRANSFER-* → OWNERSHIP_TRANSFER/OWNERSHIP_RIGHT → TR-OE-P2-006`.

## 41. Definition of Ready

Policy blockers, actors, lifecycle, old-grant/license effects, privacy and atomicity are explicit.

## 42. Definition of Done

Transfer cannot be mistaken for Household role transfer, cannot create two active owners, has validated Gherkin and is ready for a separately approved runtime task.
