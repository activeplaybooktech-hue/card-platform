# UC-PACK-001 / OCL-SF-004 — Storage Reservation, Management & Eviction

## 1. Metadata

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; TECHNICAL_REVIEW_PASSED`

## 2. Capability, Feature and Use Case ID

`CAP-08`; `PACK-001`; `UC-PACK-001/OCL-SF-004`.

## 3. Module owner

Device storage coordinator/`MOD-PACK`; OS owns physical free-space facts.

## 4. Actors

Adult/caregiver, device storage coordinator and OS.

## 5. Goal

Reserve sufficient space and remove only safe local content with transparent adult control.

## 6. Trigger

Download/update preflight, OS storage pressure, manual management/removal or corrupted/missing files.

## 7. Preconditions

Known pack size estimate, staging overhead, active/session/LKG pins and current local registry.

## 8. Success postconditions

Reservation or deterministic eviction/removal receipt is durable; protected generations and rights remain.

## 9. Minimum guarantee on failure

Never delete active, pinned, required LKG or ownership/entitlement data; no write outside sandbox.

## 10. Scope and out of scope

In: estimate, reservation, insufficiency, size views, manual remove, safe cache eviction, restore. Out: quota values and OS filesystem implementation.

## 11. Main flow

1. Calculate required safe bytes.
2. Query OS space.
3. Reserve or propose explainable eviction candidates.
4. Obtain adult confirmation where required.
5. Revalidate pins/space.
6. Apply local cleanup.
7. Record result and update DeviceContentStatus.

## 12. Alternative flows

Space changes mid-download; remove unused asset/cache; OS deletes app files; restore a removed pack through fresh eligibility/download.

## 13. Exception flows

Insufficient space, reservation failure, permission/filesystem error, pack in use, sole LKG protected or cache corruption.

## 14. Business Rules

`BR-STORAGE-001..007`, `BR-INTEGRITY-006`, `BR-OFFRUN-005`.

## 15. Field validation

Non-negative bounded byte estimates, opaque local IDs, normalized sandbox paths, protected-pin/version snapshot.

## 16. Authorization and recent auth

Adult confirms destructive local removal. Backend is not asked to infer ownership loss; policy-driven cache cleanup is bounded/versioned.

## 17. Device requirements

Filesystem capability, durable registry/pins, atomic local metadata updates and OS deletion health detection.

## 18. Privacy

No upload of file paths, child usage history or precise device inventory; aggregate size/count buckets only.

## 19. Audit

Local plan/confirmation/result; aggregate telemetry where consent/policy allows. Rights ledger remains untouched.

## 20. UI screens and states

Candidates `OCL-P-012`, `OCL-P-013`, `OCL-P-030..032`; destructive confirmation and large-text required.

## 21. Data read/write

Read OS space/local registry/pins/policy. Write StorageReservation, CacheEvictionPlan, PackRemovalRecord and DeviceContentStatus.

## 22. Transaction boundary

Server none for local cleanup except optional acknowledgement. Local plan application and registry update recover consistently.

## 23. Local atomicity

Recheck pins before deletion; remove one eligible generation/asset set then commit registry receipt; crash repair reconciles files to registry.

## 24. Idempotency

Repeated removal of already removed generation returns stable success; plan version conflicts require recomputation.

## 25. Concurrency

Session pin/update activation/cleanup race: pin and active/LKG protection win; cleanup aborts stale plan.

## 26. API mapping

`API-OCL-FAM-014`, `API-OCL-FAM-015`; gaps.

## 27. Event mapping

`StoragePressureDetected`, candidate `PackRemoved`, DeviceContentStatus change.

## 28. Error and recovery

Storage/filesystem/PACK_IN_USE; free space, cancel, retry, restore/re-download, registry health repair.

## 29. Telemetry

Required/free/freed buckets, plan outcome and protected-count bucket; no child usage or raw path.

## 30. NFR

Measure estimation error, overhead, cleanup duration and crash recovery; targets require device benchmarks.

## 31. Gherkin

`storage.feature`: changing space, protected active/LKG/session, manual confirmation, OS deletion and corruption.

## 32. Negative security

Traversal/symlink-like escape where applicable, forged unpin, stale plan, broad delete and rights deletion are denied.

## 33. Dependencies

InstalledPack registry, session content lease/pin, update/rollback policy and OS filesystem adapter.

## 34. Owner Decisions

`OCL-OD-005`, `OCL-OD-013`, `OCL-OD-021`, `OCL-OD-022`.

## 35. Traceability

`OCL-TR-004`; item coverage `OCL-REQ-068..OCL-REQ-084`.

## 36. Definition of Ready

Quota/eviction/LKG policy and parent copy are approved; platform crash-consistency spike complete.

## 37. Definition of Done

All protected-content races pass; no rights change or sandbox escape occurs; removal/restore are explicit and testable.
