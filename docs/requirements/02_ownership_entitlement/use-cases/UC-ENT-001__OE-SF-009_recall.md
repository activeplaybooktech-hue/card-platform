# UC-ENT-001 / OE-SF-009 — Recall lifecycle

## 1. Document metadata

- Status `APPROVED`; baseline `OWNERSHIP-ENTITLEMENT-1.0`; Phase 2; runtime/non-P0 visual implementation remains a separate task.

## 2. Capability ID

`CAP-06; CAP-07; CAP-13; CAP-17`.

## 3. Feature ID

`ENT-001` with Physical/Safety dependencies.

## 4. Use Case ID

Canonical `UC-ENT-001`; Subflow `OE-SF-009`.

## 5. Module owner

Recall authority `MOD-SAFETY`; manufacturing provenance `MOD-PHYSICAL`; entitlement effect `MOD-ENT`; audit/incident dependencies.

## 6. Primary and secondary actors

Authorized Safety/Incident workflow and entitlement service; affected owner/member receives permitted status. Support handles guidance. Agent cannot approve recall or compensation.

## 7. Business goal

Áp dụng recall đúng product/edition/batch/pack/content để bảo vệ an toàn, chặn activation/runtime cần thiết và vẫn giữ provenance/ownership history.

## 8. Trigger

Approved safety recall, severity/effective-scope update, replacement/supersession or retirement after support obligations.

## 9. Preconditions

Recall decision signed/approved by authorized human workflow; exact affected scope/version known; event authentic; state/idempotency/correlation available.

## 10. Success postconditions

Affected PackInstance/source/license/access caches receive versioned recall effect; activation/runtime blocks as policy requires; ledger/audit/outbox commit; ownership history not deleted.

## 11. Minimum guarantee on failure

Safety-critical uncertainty fails closed for affected content/activation; unaffected sources remain; no compensation or ownership deletion is invented.

## 12. In scope

Recall creation/application, pack/edition/batch/content scope, activation/runtime/license effects, resolver behavior, notification requirement and audit.

## 13. Out of scope

Who approves recall, exact severity matrix/SLA, compensation/replacement/mandatory monetary remedy, customer copy/visual and implementation.

## 14. Main flow

1. Receive authenticated approved recall record/event.
2. Validate scope, version, severity, effective time and authority.
3. Deduplicate and lock recall/source lineage.
4. Transition affected PackInstance/source or publish versioned restriction.
5. Block new activation and affected runtime/refresh according to safety policy.
6. Invalidate affected resolver/cache/license versions without deleting ownership provenance.
7. Append ledger where entitlement effect changes, audit/outbox and idempotency outcome.
8. Expose permitted guidance/status for affected users/support.

## 15. Alternative flows

Content-only recall leaves safe physical/digital components; replacement/superseding edition restores approved access; recall scope expands by new version; unaffected source preserves other access.

## 16. Exception flows

Unsigned/unapproved recall, scope mismatch, stale update, duplicate event, unavailable signing authority, notification failure, compensation request or audit failure.

## 17. Business Rules

`BR-RECALL-001..008`, `BR-ENT-008`, `BR-ACT-008`, `BR-OFFLINE-*`, `BR-OWN-010..012`.

## 18. Field validations

Opaque recall/product/edition/batch/pack/content IDs; authority/signature/version/effective time; severity allowlist; reason/message references; no unrestricted incident data.

## 19. Authorization

Only approved Safety/Incident workflow creates/changes recall; entitlement service applies exact scope; Support cannot clear recall; Agent cannot approve/publish/compensate.

## 20. Recent-auth requirement

Operator approval follows its own strong authorization/dual-control; consumer viewing requires normal authorized scope. Exact operator policy is outside this module.

## 21. Rate limit and risk control

Recall commands are tightly allowlisted, signed, versioned and replay-protected; anomalous attempts alert Security.

## 22. Privacy

Customer projection contains only necessary product/safety guidance; no incident investigator, supplier secret, other customer, child or claimant data.

## 23. Audit

Record authority/approval reference, affected scope/version, transition/effect, before/after allowlist, outcome, correlation and notification status; preserve history.

## 24. UI screens and states

Future activation/library/offline/support screens cover recalled states. Phase 2 creates no prototype, screenshot or human approval.

## 25. Data read/write

Read approved recall/release/pack/source/license mappings; write logical Recall/effects, versions, ledger, audit/outbox/idempotency. No schema prescribed.

## 26. Transaction boundary

Recall state/effect, mandatory ledger/audit/outbox and version publication commit atomically; downstream delivery retries idempotently.

## 27. Locking

Serialize by recall scope/version and affected source; deterministic ordering for concurrent mandatory-remedy/transfer/recall.

## 28. Idempotency

Same recall version applies once; expanded/corrected scope is a new version/entry; no update-in-place of released history.

## 29. Concurrency

Recall wins safety guard against activation/transfer/refresh when effective; stale source transition cannot clear it.

## 30. API mapping

No entitlement-facing recall status/detail or support guidance contract is complete; matrix only, no OpenAPI changes.

## 31. Event mapping

Candidate `PackRecalled`; related release/physical events require mapping. Event schema and consumers are missing.

## 32. Error mapping

`PACK_RECALLED`, `RECALL_SOURCE_UNVERIFIED`, `RECALL_SCOPE_CONFLICT`, `RECALL_VERSION_STALE`, `TRANSFER_NOT_ALLOWED`, `OFFLINE_LICENSE_REVOKED`, `AUDIT_WRITE_FAILED`.

## 33. Recovery

Retry delivery, refresh recall/version mapping, use approved replacement/supersession, route support; never bypass recall locally.

## 34. Telemetry

Allow recall version/scope category/effect/outcome/correlation; prohibit raw incident evidence, claimant/customer/child data.

## 35. NFR

Fail-closed safety, signed authority, exact scope, immutable versioning, rapid propagation, source independence and auditability.

## 36. Gherkin scenarios

Planned Phase 6: pre-claim recall, claimed pack recall, content-only scope, offline revoke on refresh, duplicate/stale recall, unaffected source and audit failure.

## 37. Negative-security scenarios

Forged recall, Agent approval, Support clear, stale event, scope broadening, client bypass, cache/license replay and incident-data leak.

## 38. Dependencies

Physical edition/release/twin mappings, Safety approval, Phase 1 activation/resolver, Offline/mandatory-remedy/Support subflows and audit.

## 39. Owner Decisions

`OE-ODG-019` compensation; `OE-ODG-021` MOD-SAFETY author/independent-approver authority; `OD-041` retention.

## 40. Traceability

`CAP-07/CAP-17 → ENT-001 → UC-ENT-001/OE-SF-009 → BR-RECALL-* → RECALL/PACK_INSTANCE → TR-OE-P2-009`.

## 41. Definition of Ready

Authority, scope, version, activation/runtime/license effects, compensation and recovery are explicit and signed.

## 42. Definition of Done

Recall has validated Gherkin and can fail closed for safety without deleting ownership history or inventing compensation; runtime implementation requires a separate task.
