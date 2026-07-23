# UC-PACK-001 / OCL-SF-003 — Download Intent, Download & Resume

## 1. Metadata

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; TECHNICAL_REVIEW_PASSED`

## 2. Capability, Feature and Use Case ID

`CAP-08`; `PACK-001`; `UC-PACK-001/OCL-SF-003`.

## 3. Module owner

`MOD-PACK` owns intent; device delivery coordinator owns local job/parts. Provider remains abstract.

## 4. Actors

Adult/caregiver, registered device, delivery gateway and OS background scheduler.

## 5. Goal

Download exact eligible pack reliably across interruption without confusing transport authorization with license.

## 6. Trigger

Adult selects download/update or approved policy schedules it.

## 7. Preconditions

Published pack, valid effective decision/license, compatible device/app, network choice and storage preflight.

## 8. Success postconditions

DownloadReceipt for exact manifest/job lineage is durable and job becomes `READY_TO_INSTALL/COMPLETED` as defined.

## 9. Minimum guarantee on failure

Verified parts may be safely resumed; active/LKG remains; no partial pack is visible.

## 10. Scope and out of scope

In: intent, reference refresh, Wi-Fi/mobile/background, parts, pause/resume/cancel/retry/crash. Out: CDN selection and activation.

## 11. Main flow

1. Re-resolve eligibility.
2. Preflight network/storage.
3. Create idempotent intent/job.
4. Acquire opaque access references.
5. Download exact parts/assets.
6. Verify transport part identity.
7. Persist progress/receipt.
8. Handoff to integrity/install.

## 12. Alternative flows

Wi-Fi wait, explicit mobile-data consent, background restriction, URL refresh, per-asset/full retry, duplicate request.

## 13. Exception flows

Network loss, app close/reboot, rate limit, provider error, logout, member/device revoke, recall and storage change.

## 14. Business Rules

`BR-DOWNLOAD-001..008`, `BR-STORAGE-001`, `BR-OFFLIC-008`.

## 15. Field validation

Exact intent/job/pack/manifest/object/range IDs; bounded progress/retry; URL/token never logged; normalized object mapping.

## 16. Authorization and recent auth

Backend validates current scope before intent/reference issue. Pause/resume/cancel allowed only for scoped device/adult; no recent auth unless policy marks action sensitive.

## 17. Device requirements

Durable job registry, network-class detection, background capability reporting, safe staging root and crash-recovery checkpoint.

## 18. Privacy

No IP/GPS/fingerprint/child activity in intent or telemetry; network class only.

## 19. Audit

Server intent/reference issue and authorization outcomes; device state/aggregate telemetry. Signed URL/body not logged.

## 20. UI screens and states

Candidates `OCL-P-004..011`, `OCL-P-018`, `OCL-P-032`; Trust Layer with explicit pause/cancel/network choice.

## 21. Data read/write

Read eligibility/manifest/network/storage policy. Write DownloadIntent, DownloadJob, Part, Receipt and bounded telemetry.

## 22. Transaction boundary

Intent/idempotency/audit commit server-side. Local part/checkpoint update is atomic per part/job version.

## 23. Local atomicity

Write part to temp then verify/rename/register; never mark a part verified before durable content and metadata agree.

## 24. Idempotency

Same intent/job returns existing lineage; retry reference does not duplicate job; cancel/replay returns terminal result.

## 25. Concurrency

Only approved concurrent jobs; duplicate pack/device converges. Revoke/recall prevents progression after newer version observed.

## 26. API mapping

`API-OCL-FAM-006`, `API-OCL-FAM-007`; gaps.

## 27. Event mapping

`DownloadIntentCreated`, `PackDownloadStarted/Paused/Completed`, `StoragePressureDetected`.

## 28. Error and recovery

All Download/Network/Storage errors; refresh references, wait, resume exact parts, cancel safely or re-resolve.

## 29. Telemetry

Start latency, bytes bucket, resume success, retry/failure category, network class/background state; no URL/token/child data.

## 30. NFR

Measure start latency, resume success, bandwidth/battery/memory/background reliability by synthetic network profiles.

## 31. Gherkin

`download_resume.feature`: interruption, restart, URL expiry, duplicate, mobile confirmation, revoke/recall.

## 32. Negative security

Forged/expired references, cross-device job access, range mix, path escape, token logging and replay after revoke.

## 33. Dependencies

Eligibility/license, manifest, provider-neutral delivery gateway, OS network/background/storage adapter.

## 34. Owner Decisions

`OCL-OD-006..011`, `OCL-OD-019`, `OCL-OD-025`.

## 35. Traceability

`OCL-TR-003`; item coverage `OCL-REQ-039..OCL-REQ-067`.

## 36. Definition of Ready

Transport/reference abstraction, network consent, concurrency and resume identity are approved.

## 37. Definition of Done

All interruptions resume or fail safely; completion never implies activation; duplicates and revoke/recall races are deterministic.
