# UC-PACK-001 / OCL-SF-010 — Revocation & Recall

## 1. Metadata

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; TECHNICAL_REVIEW_PASSED; COMPATIBLE_WITH_OE-SF-009`

## 2. Capability, Feature and Use Case ID

`CAP-08;CAP-15;CAP-17`; `PACK-001`; `UC-PACK-001/OCL-SF-010`.

## 3. Module owner

Recall authority `MOD-SAFETY`; entitlement effect `MOD-ENT`; installed/distribution application `MOD-PACK`.

## 4. Actors

Safety author/independent approver, security/release workflow, device runtime, adult and Support read/guidance.

## 5. Goal

Apply exact versioned revocation/recall to distribution, license, installed content and runtime while preserving provenance.

## 6. Trigger

Device/member/grant/license revoke, pack/version/asset/batch/edition recall, supersession or key/release incident.

## 7. Preconditions

Authenticated approved authority/event, exact scope/effective version/reason and current idempotency/audit context.

## 8. Success postconditions

New intents/starts/refreshes are blocked per scope; installed status/acknowledgement converges; audit/outbox preserved.

## 9. Minimum guarantee on failure

Safety uncertainty fails closed for affected new use; unaffected sources remain; ownership is not deleted and compensation is not invented.

## 10. Scope and out of scope

In: receive/apply/acknowledge/suspend/reconnect/parent guidance. Out: who finally approves beyond current decision and monetary remedy details.

## 11. Main flow

1. Validate signed/approved recall or authoritative revoke.
2. Deduplicate/version-order.
3. Apply distribution/license/effective-decision effect.
4. Sync exact device scope.
5. Suspend/block installed/runtime as severity policy requires.
6. Acknowledge observation/application.
7. Show approved Parent guidance.

## 12. Alternative flows

Asset/version-only scope, replacement/update available, offline device observes later, superseding recall narrows/changes action.

## 13. Exception flows

Forged/unapproved/stale/conflicting scope, notification/ack failure, no safe target, Support/Agent attempts clear or compensation request.

## 14. Business Rules

`BR-RECALL-001..005`, `BR-OFFLIC-006`, `BR-ROLLBACK-002`, `BR-OFFRUN-004..006`.

## 15. Field validation

Opaque recall/scope refs, allowlisted severity/action, monotonic version, effective time, approval/signature and bounded message reference.

## 16. Authorization and recent auth

Safety dual-control/approved workflow; Support masked read only; Agent deny. Consumer read is scoped and cannot clear recall.

## 17. Device requirements

Signed/versioned state sync, local acknowledgement, exact InstalledPack mapping, safe-stop/fallback and offline reconnect reconciliation.

## 18. Privacy

Parent gets necessary safety guidance only; no investigator/supplier/other customer/child/claimant details.

## 19. Audit

Authority/approval/scope/version/effect, delivery/ack status, device aggregate, actor/service and correlation; immutable history.

## 20. UI screens and states

Parent `OCL-P-026..029`, Operator `OCL-O-012..014`, Child `OCL-C-002..004`; human-approved safety copy required.

## 21. Data read/write

Read recall/release/pack/license/device mappings. Write revocation entries, DeviceContentStatus, acknowledgement and incident/audit/outbox.

## 22. Transaction boundary

Authoritative recall state/effect/audit/outbox atomic server-side; device application/ack is local durable then retryable sync.

## 23. Local atomicity

Device applies higher version to exact scope and updates usable projection consistently; it does not delete pinned bytes mid-read.

## 24. Idempotency

Same recall/revoke version applies once; supersession is a new version. Duplicate ack returns stable result.

## 25. Concurrency

Recall/revoke wins activation/refresh/rollback target. Active-session action follows approved severity; unaffected sources evaluated independently.

## 26. API mapping

`API-OCL-FAM-012..013`, `API-OCL-OPS-006`, `API-OCL-OPS-008..010`; gaps.

## 27. Event mapping

`OfflinePackRevoked`, `DeviceContentAccessRevoked`, `PackRecallIssued/Acknowledged`, `InstalledPackSuspended`, license events.

## 28. Error and recovery

Pack/license/revocation/recall ack/rollback/fallback errors; sync, approved update/replacement/support; never bypass locally.

## 29. Telemetry

Version/scope/severity category, delivery/ack/outcome latency buckets; no raw incident or child data.

## 30. NFR

Measure propagation/ack convergence by online/offline cohort; critical targets remain Owner/Safety decisions.

## 31. Gherkin

`recall_revocation.feature`: all scopes, offline reconnect, stale/duplicate, active session, replacement and unaffected source.

## 32. Negative security

Forged recall, stale downgrade, scope broadening, Agent/Support clear, recalled rollback and cache/license replay.

## 33. Dependencies

Approved `OE-SF-009`, Safety authority, Release/Physical mappings, entitlement resolver/license, device sync and support.

## 34. Owner Decisions

`OE-ODG-019/021`, `OCL-OD-014`, `OCL-OD-018`, `OCL-OD-021`.

## 35. Traceability

`OCL-TR-010`; item coverage `OCL-REQ-163..OCL-REQ-179`.

## 36. Definition of Ready

Authority, severity/action matrix, scope mapping, copy, acknowledgement/SLA and replacement/remedy boundaries approved.

## 37. Definition of Done

Recall/revoke overrides stale allow exactly in scope, is auditable/acknowledged, preserves ownership and never exposes unsafe detail to child.
