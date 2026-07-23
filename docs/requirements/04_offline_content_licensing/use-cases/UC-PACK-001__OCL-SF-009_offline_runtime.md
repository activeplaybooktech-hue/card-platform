# UC-PACK-001 / OCL-SF-009 — Offline Runtime Availability & Reconnect

## 1. Metadata

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; CHILD_SAFETY_REVIEW_PASSED`

## 2. Capability, Feature and Use Case ID

`CAP-08;CAP-11`; `PACK-001;PLAY-003`; `UC-PACK-001/OCL-SF-009`.

## 3. Module owner

Family Runtime owns session behavior; `MOD-PACK` supplies active local snapshot; `MOD-ENT` supplies license decision.

## 4. Actors

Caregiver/adult, child participant, device runtime, local Linker/player and reconnect sync services.

## 5. Goal

Start and complete safe offline play from verified local content with handoff and graceful recovery.

## 6. Trigger

App starts/no network, caregiver scans/selects cards, local asset is needed, license changes or network returns.

## 7. Preconditions

Active verified InstalledPackVersion, locally verifiable license/evaluation snapshot, compatible runtime and approved fallback.

## 8. Success postconditions

Local resolve/media/dynamic episode/handoff work deterministically; minimal session/telemetry data queues for safe sync.

## 9. Minimum guarantee on failure

No partial/corrupt/unlicensed content, no generative call, no technical/paywall child UI; safe fallback/stop and Parent gate.

## 10. Scope and out of scope

In: offline startup/library/scan/linker/media/episode/handoff/local queue/reconnect. Out: detailed Play FRS behavior and AI generation.

## 11. Main flow

1. Read atomic active pack snapshot.
2. Verify local license/time/version and pack health.
3. Start session pinned to exact versions.
4. Resolve via released local Linker.
5. Play approved local assets once.
6. Enter mandatory `SCREEN_HANDOFF`.
7. Queue minimal local summary/events.
8. Reconcile on reconnect.

## 12. Alternative flows

Static fallback, unsupported combination, missing optional asset, summary pending sync, license near expiry but current start permitted by approved policy.

## 13. Exception flows

No local pack, missing/corrupt asset, license expires/revoke observed mid-session, recall, no fallback or reconnect conflict.

## 14. Business Rules

`BR-OFFRUN-001..006`, `BR-INTEGRITY-003`, `BR-STORAGE-003`, `BR-RECALL-*`.

## 15. Field validation

Exact session pack/release/license snapshot, local card IDs from released data, allowlisted event fields and bounded offline queue.

## 16. Authorization and recent auth

Caregiver/member/child scope is evaluated before new start. Parent gate precedes technical/license/commerce handling; ChildProfile never authenticates.

## 17. Device requirements

Local active registry, license verifier, health check, Linker/media player/fallback, session pin and durable bounded queue.

## 18. Privacy

No camera frame persistence, child score/ranking/diagnosis, raw voice/media, precise location or unnecessary child data in queue.

## 19. Audit

Server audit on refresh/revocation; local operational events are minimal and idempotently synced. No raw child interaction narrative.

## 20. UI screens and states

`OCL-C-001..004` plus existing Play/Scan/Handoff screens. Wonder Layer, one action, reduced motion/large text and no commerce.

## 21. Data read/write

Read active pack/license/local linker/media. Write opaque session reference, minimal event/summary queue and pin lifecycle.

## 22. Transaction boundary

Session starts with one immutable content/license snapshot and pin. Queue append is local durable/idempotent.

## 23. Local atomicity

Active pointer read and session pin acquisition form a consistent snapshot; cleanup/activation cannot invalidate it.

## 24. Idempotency

Reconnect sync deduplicates events; repeated local resolution is deterministic for same release/context.

## 25. Concurrency

Session pin wins cleanup/update switch for that session. Recall severity policy controls mid-session behavior; no stale cached allow for new start.

## 26. API mapping

Existing session/resolve APIs plus license/revocation/status gaps; offline path does not call provider.

## 27. Event mapping

Existing session events, `OfflineTelemetrySyncRequested`, DeviceContent/License/Recall events.

## 28. Error and recovery

License/pack/runtime/fallback errors map to safe projections; Parent Mode handles reconnect/download/license.

## 29. Telemetry

Offline start/result, fallback category, local latency, queue size/age bucket and sync outcome; no child PII/provider/token.

## 30. NFR

Measure offline startup/local resolve/content start, queue durability and battery/memory; existing proposed latency targets remain subject to device benchmark.

## 31. Gherkin

`offline_runtime.feature` and `child_safe_fallback.feature`.

## 32. Negative security

Partial/staging path access, corrupt asset bypass, forged license, runtime provider call, child paywall/error detail and queue data excess.

## 33. Dependencies

Play/Linker/Handoff baseline, installed pack, license/trusted-time, storage pins, recall and offline telemetry queue.

## 34. Owner Decisions

`OCL-OD-003`, `OCL-OD-014`, `OCL-OD-021`, `OCL-OD-024`.

## 35. Traceability

`OCL-TR-009`; item coverage `OCL-REQ-140..OCL-REQ-162`.

## 36. Definition of Ready

Child fallback, mid-session expiry/recall severity, queue retention and screen Batch D approved.

## 37. Definition of Done

All offline paths use released verified local content, always hand off, never call AI/provider or show commerce/technical detail to child.
