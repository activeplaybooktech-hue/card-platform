# UC-PACK-001 / OCL-SF-007 — Pack Update Lifecycle

## 1. Metadata

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; TECHNICAL_REVIEW_PASSED`

## 2. Capability, Feature and Use Case ID

`CAP-08;CAP-15`; `PACK-001`; `UC-PACK-001/OCL-SF-007`.

## 3. Module owner

`MOD-PACK` coordinates; Release owns target publication and policy authority remains approved configuration.

## 4. Actors

Adult/caregiver, device updater, delivery/verifier/registry, entitlement and release services.

## 5. Goal

Detect, download, verify and atomically activate optional/required pack updates without disrupting active sessions.

## 6. Trigger

Published compatible update, app reconnect/start, policy schedule or restore/recall replacement.

## 7. Preconditions

Current InstalledPackVersion known; target Published Pack exact; eligibility, compatibility, network/storage and rollout permit.

## 8. Success postconditions

Target active with activation receipt; prior retained as approved LKG; device status acknowledged.

## 9. Minimum guarantee on failure

Current active remains usable if still authorized/safe; failed target is retryable/quarantined.

## 10. Scope and out of scope

In: detection, optional/required, full/delta candidate, background, deferred activation, multiple pack planning. Out: deciding defaults/priority values.

## 11. Main flow

1. Evaluate target and policy.
2. Pin exact source/target.
3. Create update plan/download job.
4. Verify/install target.
5. Wait for session-safe boundary.
6. Revalidate rights/recall/compatibility.
7. Atomic switch.
8. Retain LKG and acknowledge.

## 12. Alternative flows

Optional deferral, Wi-Fi wait, full instead of delta, multiple packs serialized/prioritized, new license after renewal/grant change.

## 13. Exception flows

Target paused/revoked/recalled, app incompatible, entitlement expires, storage/network failure, verification/activation failure or session never reaches policy boundary.

## 14. Business Rules

`BR-UPDATE-001..005`, `BR-INSTALL-001..004`, `BR-DOWNLOAD-*`, `BR-ROLLBACK-*`.

## 15. Field validation

Exact source/target versions/digests, policy/rollout version, update mode allowlist, schedule and expected active pointer.

## 16. Authorization and recent auth

Automatic/manual update cannot bypass entitlement/license. Parent confirmation/network choice follows approved policy; no child action.

## 17. Device requirements

Background capability, safe dual-generation storage, session pin/safe boundary, atomic activation and LKG retention.

## 18. Privacy

Priority cannot use child score/profile; coarse usage bucket only if approved and minimized.

## 19. Audit

Server rollout/policy and device update outcome, source/target/receipt versions, defer/failure category and correlation.

## 20. UI screens and states

`OCL-P-017..020`, `OCL-P-033..034`; no update prompt in Child Play.

## 21. Data read/write

Read release/update policy, entitlement/license, compatibility, storage/pins. Write PackUpdatePlan, job/receipts, InstalledPack and status.

## 22. Transaction boundary

Each server command independent/idempotent; local activation one atomic boundary.

## 23. Local atomicity

Target remains staging/verified until safe CAS. Current active files never mutate in place.

## 24. Idempotency

One update plan per exact source/target/device intent; identical retries converge.

## 25. Concurrency

Multiple pack jobs follow approved concurrency; same logical pack serialized. Revoke/recall and session pin guards win.

## 26. API mapping

Uses discovery/download/status gaps; no dedicated final API approved.

## 27. Event mapping

`PackUpdateAvailable`, candidate update-plan events, `PackUpdateActivated/Failed`.

## 28. Error and recovery

Update/download/storage/integrity/install errors; preserve old, retry, full fallback or safe stop if old is unsafe.

## 29. Telemetry

Detection-to-ready, download/verification/activation success, defer reason, update mode and rollback rate; aggregate/minimal.

## 30. NFR

Measure update success, battery/bandwidth/storage and safe activation delay; targets require pilot.

## 31. Gherkin

`update.feature`: optional/required, full/delta guard, background, session defer, rights expiry, pause/revoke and old-safe failure.

## 32. Negative security

Downgrade/mix-and-match, target substitution, stale rollout/rights, forced activation during session and recalled update.

## 33. Dependencies

Release/rollout, discovery, download, integrity, install, storage, license and session pins.

## 34. Owner Decisions

`OCL-OD-008..013`, `OCL-OD-020`, `OCL-OD-023..024`.

## 35. Traceability

`OCL-TR-007`; item coverage `OCL-REQ-109..OCL-REQ-128`.

## 36. Definition of Ready

Update policy/mode/priority/concurrency/LKG values and UI Batch B approved.

## 37. Definition of Done

All target failures preserve prior active where safe; no mid-session/unauthorized/incompatible/recalled activation.
