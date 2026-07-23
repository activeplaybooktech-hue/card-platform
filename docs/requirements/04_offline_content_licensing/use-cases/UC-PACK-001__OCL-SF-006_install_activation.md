# UC-PACK-001 / OCL-SF-006 — Staged Install & Atomic Activation

## 1. Metadata

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; MOBILE_RELIABILITY_REVIEW_PASSED`

## 2. Capability, Feature and Use Case ID

`CAP-08`; `PACK-001`; `UC-PACK-001/OCL-SF-006`.

## 3. Module owner

Device pack registry under `MOD-PACK`; platform adapter implements filesystem/database atomicity.

## 4. Actors

Device installer/verifier/registry, authorized adult for explicit action, entitlement/safety guards.

## 5. Goal

Materialize a complete version and switch runtime atomically while preserving the prior active/LKG.

## 6. Trigger

Download is ready, verification passes and activation is requested/scheduled.

## 7. Preconditions

Exact DownloadReceipt, PASSED IntegrityVerification, compatible target, current authorization/recall versions, sufficient storage and no blocking session pin.

## 8. Success postconditions

Target InstalledPackVersion is ACTIVE through one durable pointer/registry/activation-receipt commit; prior becomes LKG candidate.

## 9. Minimum guarantee on failure

Prior active pointer remains; target is not reported active; staging can be retried/rolled back.

## 10. Scope and out of scope

In: staging, install, atomic activation, acknowledgement, crash recovery, health check. Out: selecting concrete filesystem/DB implementation.

## 11. Main flow

1. Create immutable staging generation.
2. Materialize/index verified files.
3. Persist installed-version record.
4. Revalidate receipt, authorization, safety, compatibility and pins.
5. Compare-and-swap active pointer with expected version.
6. Commit PackActivationRecord.
7. Expose new complete snapshot to new sessions.

## 12. Alternative flows

Activation deferred for active session; identical replay; target already active; crash after commit recovered from receipt.

## 13. Exception flows

Install write/index failure, insufficient space, stale pointer, authorization/recall change, crash before/during/after activation and failed health check.

## 14. Business Rules

`BR-INSTALL-001..005`, `BR-INTEGRITY-002..006`, `BR-STORAGE-003..004`.

## 15. Field validation

Exact pack/release/manifest/generation/receipt/pointer versions; target path only; no client-provided entitlement result.

## 16. Authorization and recent auth

Activation consumes current signed/evaluation facts; it cannot grant rights. Explicit manual activation follows current adult scope; no invented step-up.

## 17. Device requirements

Durable registry, atomic pointer/CAS or equivalent, fsync/transaction semantics, startup reconciliation and immutable generation reads.

## 18. Privacy

Installed registry contains content/version/device operational references only, no child/session history; session pin is opaque.

## 19. Audit

From/to pointer, verification/license/evaluation snapshots, result, crash-recovery path and correlation; no raw token/path.

## 20. UI screens and states

Parent `OCL-P-015`, `OCL-P-016`, `OCL-P-019`, `OCL-P-020`; Child runtime sees old or new complete snapshot only.

## 21. Data read/write

Read DownloadReceipt, verification, authorization/safety/compatibility, registry/pins. Write InstalledPackVersion, pointer and PackActivationRecord.

## 22. Transaction boundary

Active pointer, target ACTIVE state and activation receipt commit as one local atomic boundary.

## 23. Local atomicity

Platform spike must prove crash before/after every durability boundary resolves to exactly one complete active generation.

## 24. Idempotency

Same target/intent returns committed outcome; different target with stale expected pointer conflicts.

## 25. Concurrency

Activation/session start: session pins one observed complete pointer. Activation/update/rollback/cleanup serialize by installed-pack version.

## 26. API mapping

`API-OCL-FAM-009`, `API-OCL-FAM-011`; acknowledgements only, no remote activation authority implied.

## 27. Event mapping

`PackInstalled`, candidate `InstalledPackActivated`, DeviceContentStatus change. Existing canonical `PackActivated` is not reused because it denotes a different entitlement/physical-claim activation.

## 28. Error and recovery

PACK_INSTALL_FAILED, PACK_ATOMIC_ACTIVATION_FAILED, PACK_IN_USE, storage/integrity/revocation errors; retry/reconcile/quarantine/keep old.

## 29. Telemetry

Install/activation duration, outcome, crash-recovery category and device class; no child/session detail.

## 30. NFR

Measure install/activation/startup-recovery latency and storage overhead; atomicity is correctness, not percentile.

## 31. Gherkin

`install_activation.feature`: crash matrix, CAS conflict, session pin, acknowledgement and old-version preservation.

## 32. Negative security

Bypass verification, modify staging after receipt, forged pointer/receipt, stale license/recall and sandbox overwrite.

## 33. Dependencies

Download, integrity, storage, license/effective decision, recall and platform atomic-storage capability.

## 34. Owner Decisions

`OCL-OD-002`, `OCL-OD-005`, `OCL-OD-013`, `OCL-OD-019`.

## 35. Traceability

`OCL-TR-006`; item coverage `OCL-REQ-100..OCL-REQ-108`.

## 36. Definition of Ready

Platform atomicity design/spike, registry schema contract, pin semantics and acknowledgement gap approved.

## 37. Definition of Done

Fault-injection proves no partial/multiple active generation and old active survives every pre-commit failure.
