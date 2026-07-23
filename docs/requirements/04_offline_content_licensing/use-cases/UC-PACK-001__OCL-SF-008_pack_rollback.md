# UC-PACK-001 / OCL-SF-008 — Pack Rollback & Safe Fallback

## 1. Metadata

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; SECURITY_RELEASE_REVIEW_PASSED`

## 2. Capability, Feature and Use Case ID

`CAP-08;CAP-15`; `PACK-001`; `UC-PACK-001/OCL-SF-008`.

## 3. Module owner

Device pack registry performs local rollback; Release/Safety define valid target restrictions.

## 4. Actors

Device recovery workflow, authorized adult, release/incident operator and verifier.

## 5. Goal

Return atomically to a verified safe eligible version after crash/integrity/release/operator trigger.

## 6. Trigger

Post-update crash/health failure, integrity incident, release suspension, authorized rollback command or manual recovery.

## 7. Preconditions

Candidate target retained, previously verified/active, integrity still valid, compatible, authorized and not revoked/recalled/below minimum-safe-version.

## 8. Success postconditions

Target becomes active atomically and PackRollbackRecord/event/status is durable.

## 9. Minimum guarantee on failure

No invalid target activates; runtime uses approved fallback/SCREEN_HANDOFF or remains on current safe version.

## 10. Scope and out of scope

In: target selection/validation, atomic switch, failure/no-target fallback. Out: server release rollback implementation and LKG count.

## 11. Main flow

1. Determine trigger/scope.
2. Enumerate retained candidates.
3. Validate verification/compatibility/authorization/recall/min-safe facts.
4. Select approved LKG deterministically.
5. Wait for session-safe boundary if permitted.
6. Atomic pointer switch.
7. Record/acknowledge.

## 12. Alternative flows

Current version remains safe so no rollback; redownload known-good target; operator-directed exact target passes same guards.

## 13. Exception flows

Target absent/corrupt/incompatible/recalled/revoked, pointer conflict, filesystem failure or no fallback.

## 14. Business Rules

`BR-ROLLBACK-001..004`, `BR-INSTALL-002..004`, `BR-RECALL-001..004`.

## 15. Field validation

Exact from/to/reason/verification/manifest/release/min-safe/recall versions; no arbitrary client-selected unverified path.

## 16. Authorization and recent auth

Automatic safety rollback and operator command use allowlisted policy/role. Adult manual rollback cannot bypass target guards.

## 17. Device requirements

Retained immutable LKG, active pointer atomicity, startup health/recovery and safe fallback assets.

## 18. Privacy

No child/session content in record; session pin/safe boundary represented by opaque state.

## 19. Audit

Trigger, candidates/result, from/to, validation receipts, actor/service, event/correlation and failure.

## 20. UI screens and states

`OCL-P-021`, `OCL-P-022`, `OCL-P-020`; Child uses `OCL-C-003`.

## 21. Data read/write

Read InstalledPackVersions/receipts/authorization/safety/compatibility. Write PackRollbackRecord, pointer and DeviceContentStatus.

## 22. Transaction boundary

Local pointer/active states/rollback receipt commit atomically; remote acknowledgement is retryable.

## 23. Local atomicity

Same fault-injection guarantees as forward activation.

## 24. Idempotency

Same rollback intent returns committed outcome; already-active target is stable success.

## 25. Concurrency

Rollback/update/activation serialize by pack pointer. New recall/revoke invalidates target before commit.

## 26. API mapping

No final family rollback API; report/status gaps apply. Operator release rollback API does not substitute local rollback.

## 27. Event mapping

`PackRollbackCompleted`, DeviceContentStatus and integrity incident events.

## 28. Error and recovery

Rollback target missing/invalid/failed/safe fallback unavailable; redownload, support/incident and safe stop.

## 29. Telemetry

Trigger category, target availability, duration/outcome/fallback; no child/incident secret.

## 30. NFR

Measure rollback time and success under crash/storage/device classes; existing release rollback SLA is not copied as local SLA.

## 31. Gherkin

`rollback.feature`: crash/integrity/suspend/operator, invalid/recalled target, atomic success/failure and no-target fallback.

## 32. Negative security

Downgrade below minimum-safe-version, recalled target, forged operator command and stale verification receipt are denied.

## 33. Dependencies

Installed registry/LKG, integrity, compatibility, license/effective decision, recall and safe fallback.

## 34. Owner Decisions

`OCL-OD-013`, `OCL-OD-014`, `OCL-OD-023`.

## 35. Traceability

`OCL-TR-008`; item coverage `OCL-REQ-129..OCL-REQ-139`.

## 36. Definition of Ready

LKG retention, minimum-safe authority, session behavior and fallback content approved.

## 37. Definition of Done

Only verified safe targets activate; atomicity/fault tests pass and absent target produces child-safe fallback.
