# UC-ENT-001 / OE-SF-010 — Support Adjustment

## 1. Document metadata

- Status `APPROVED`; baseline `OWNERSHIP-ENTITLEMENT-1.0`; Phase 2; runtime/non-P0 visual implementation remains a separate task.

## 2. Capability ID

`CAP-06; CAP-16; CAP-17`.

## 3. Feature ID

`ENT-001; SUP-001` dependency.

## 4. Use Case ID

Canonical entitlement context `UC-ENT-001`; Subflow `OE-SF-010`.

## 5. Module owner

Case/workflow `MOD-SUPPORT`; right effect `MOD-ENT`; authorization/audit `MOD-AUDIT` and Security.

## 6. Primary and secondary actors

`R-SUPPORT` proposer, independent authorized approver, `R-SECURITY/R-PLATFORM` for scoped break-glass and affected owner. Agent cannot propose an approval decision or apply adjustment.

## 7. Business goal

Giải quyết dispute/replacement/recovery bằng adjustment có evidence và separation of duties, không direct override ownership.

## 8. Trigger

Claim dispute, lost/damaged physical card, proof-of-purchase recovery, mandatory-remedy/recall case, account-access loss or detected entitlement inconsistency.

## 9. Preconditions

Authenticated scoped operator, open case, verified requester authority/evidence appropriate to action, exact resource/command scope and current versions.

## 10. Success postconditions

Proposal/approval/application states are distinct; approved effect commits through allowlisted workflow with ledger/audit/outbox; requester receives privacy-safe result.

## 11. Minimum guarantee on failure

No rights change without required approval/evidence; current ownership preserved; sensitive evidence/claimant data not leaked; failed attempt audited.

## 12. In scope

View masked provenance, propose, review, approve/reject, apply, replacement reference, break-glass boundary and correction/audit lineage.

## 13. Out of scope

Final proof matrix/retention/SLA/dual-control threshold, operator UI/visual, direct database access, migration/RLS and production workflow.

## 14. Main flow

1. Support opens scoped case and views masked provenance.
2. Verify requester authority and required independent evidence.
3. Create adjustment proposal with action/resource/reason/evidence references.
4. Route to an independent authorized approver when policy requires.
5. Approver accepts/rejects without being the proposer.
6. Allowlisted service revalidates current versions/conflicts.
7. Apply approved adjustment through normal ownership/grant/license workflow.
8. Append ledger, case/audit/outbox and notify requester safely.

## 15. Alternative flows

Request more evidence; reject; expire/cancel proposal; issue replacement card without new OwnershipRight; use narrowly scoped break-glass for view/action permitted by policy.

## 16. Exception flows

Insufficient/forged evidence, self-approval, prohibited ownership grant, stale resource, mandatory-remedy/recall conflict, break-glass expired/out-of-scope, audit failure or Agent action.

## 17. Business Rules

`BR-SUPPORT-001..012`, `BR-SUP-004`, `BR-OWN-010..012`, `BR-ACT-013/016`, security/break-glass rules.

## 18. Field validations

Opaque case/proposal/resource IDs; allowlisted action/reason; evidence references not raw secret; proposer/approver differ; exact scope/expiry/version; replacement links original ownership.

## 19. Authorization

Support read/propose only within case scope; approver separately authorized; service applies only allowlisted approved command; break-glass cannot grant ownership; Agent denied.

## 20. Recent-auth requirement

Operator step-up and customer-sensitive actions use the signed server-side purpose/TTL matrix. The operator UI cannot assert or bypass this result.

## 21. Rate limit and risk control

Case/proposal/approval limits, evidence access logging, anomaly alerts and reviewer workload controls; thresholds server-side.

## 22. Privacy

Mask contact/payment/Household/child/device data by need-to-know; never display/store activation secret; do not disclose another claimant to requester.

## 23. Audit

Immutable case/proposal/approval/application trail includes actor separation, evidence references, before/after allowlist, policy/version, break-glass scope/use/expiry and outcome.

## 24. UI screens and states

Future Visual Batch C maps to `O-028`; Family support may use `F-048/F-049`. Phase 2 creates no visual or approval evidence.

## 25. Data read/write

Read masked account/ownership/grant/license/order/pack/case provenance; write SupportAdjustment/case states, approved domain effect, ledger, audit/outbox. No schema.

## 26. Transaction boundary

Final approved adjustment and domain mutation/ledger/audit/outbox commit atomically; proposal/approval workflow states are separately versioned and audited.

## 27. Locking

Expected-version on case/proposal and affected domain resource; one terminal approval/application; deterministic conflict ordering.

## 28. Idempotency

Proposal/approve/reject/apply commands replay deterministically; correction is a new linked proposal, not overwrite.

## 29. Concurrency

Approve/reject/expire races produce one terminal proposal state; stale approval cannot apply after a resource, mandatory-remedy or recall version changes.

## 30. API mapping

Missing support adjustment proposal/detail/approve/reject/apply boundaries; generic support/entitlement APIs are insufficient. No OpenAPI edit.

## 31. Event mapping

Candidates: `SupportAdjustmentProposed`, `SupportAdjustmentApproved`, `SupportAdjustmentRejected`, `SupportAdjustmentApplied`; no schemas published.

## 32. Error mapping

`SUPPORT_ADJUSTMENT_NOT_ALLOWED`, `SUPPORT_DUAL_APPROVAL_REQUIRED`, `SUPPORT_SELF_APPROVAL_DENIED`, `SUPPORT_EVIDENCE_INSUFFICIENT`, `SUPPORT_ADJUSTMENT_CONFLICT`, `BREAK_GLASS_SCOPE_DENIED`, `AUDIT_WRITE_FAILED`.

## 33. Recovery

Request additional evidence, retry same case action, refresh versions, create correction proposal, escalate Security/Privacy/Legal; never bypass workflow.

## 34. Telemetry

Allow case/action/outcome/SLA bucket/correlation; evidence access uses restricted audit. Prohibit raw proof, secret, child/contact data in product analytics.

## 35. NFR

Separation of duties, least privilege, masked data, immutable evidence, exact break-glass scope, atomic application and traceable correction.

## 36. Gherkin scenarios

Planned Phase 6: masked view, propose/approve/apply, reject, insufficient evidence, replacement no new ownership, self-approval denial, stale conflict and break-glass expiry.

## 37. Negative-security scenarios

Support direct grant, self-approval, Agent approval, evidence exfiltration, secret entry, cross-case access, break-glass ownership grant and audit bypass.

## 38. Dependencies

Identity/security permission, ownership/activation/transfer/mandatory-remedy/recall/offline subflows, Privacy retention and audit.

## 39. Owner Decisions

`OE-ODG-007` proof/retention; `OE-ODG-020` dual approval; account recovery/transfer `OD-042`; Support SLA/attachment decisions.

## 40. Traceability

`CAP-16/CAP-17 → ENT-001/SUP-001 → UC-ENT-001/OE-SF-010 → BR-SUPPORT-* → SUPPORT_ADJUSTMENT → TR-OE-P2-010`.

## 41. Definition of Ready

Action matrix, signed evidence/retention policy, SoD, break-glass prohibitions, SLA escalation and domain effects are explicit.

## 42. Definition of Done

Support can only propose through controlled audited workflow, never direct ownership override; validated Gherkin exists and runtime/non-P0 visual work requires separate tasks.
