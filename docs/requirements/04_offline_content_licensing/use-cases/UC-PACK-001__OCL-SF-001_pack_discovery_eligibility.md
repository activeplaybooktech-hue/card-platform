# UC-PACK-001 / OCL-SF-001 — Pack Discovery & Eligibility

## 1. Metadata

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; TECHNICAL_REVIEW_PASSED`
- Baseline: `OFFLINE-CONTENT-LICENSING-1.0`

## 2. Capability, Feature and Use Case ID

`CAP-08`; `PACK-001`; `UC-PACK-001/OCL-SF-001`.

## 3. Module owner

`MOD-PACK` owns the pack projection; `MOD-ENT`, `MOD-IAM`, `MOD-RELEASE` and Platform own input facts.

## 4. Actors

Primary: authenticated adult/caregiver. Secondary: device runtime and entitlement/compatibility services. ChildProfile is scope only.

## 5. Goal

Show available, installed, updating, paused, incompatible, revoked and recalled packs without confusing rights with local state.

## 6. Trigger

Adult opens Offline Content Center, app starts/reconnects, or a release/entitlement/device fact changes.

## 7. Preconditions

Authenticated adult or bounded offline cached projection; selected Household/device context; supported schema.

## 8. Success postconditions

Each pack has an explanation-safe eligibility, compatibility, distribution, installed/download/license state and exact source versions.

## 9. Minimum guarantee on failure

Do not fabricate eligibility, erase installed content or expose other Household/source facts; cached data is marked stale/read-only.

## 10. Scope and out of scope

In: list/detail/update indicators and multi-source evaluation. Out: purchasing, entitlement mutation, download execution and provider selection.

## 11. Main flow

1. Resolve actor/Household/device scope.
2. Load published pack projection.
3. Request EffectiveEntitlementDecision per required capability.
4. Evaluate compatibility and distribution/recall state.
5. Merge device DownloadJob/InstalledPack/License status without substituting concepts.
6. Return explanation-safe projection.

## 12. Alternative flows

One source expires while another remains; Household changes; pack is installed but no longer eligible; offline cached projection is shown read-only.

## 13. Exception flows

Pack absent/unpublished/paused/revoked/recalled; device/app incompatible; device/member revoked; resolver unavailable or conflicting facts.

## 14. Business Rules

`BR-OFFPACK-001..007`, `BR-OFFLIC-001..003`, `BR-RECALL-001..003`.

## 15. Field validation

Opaque IDs, versioned facts, allowlisted source/status/reason categories, bounded size and time values; no raw claimant/risk/provider detail.

## 16. Authorization and recent auth

Backend scopes adult/member/child/device before confirming resource. Read does not normally require step-up; it cannot grant rights.

## 17. Device requirements

Report current app/platform capability and local state version; client-reported fields are not authoritative for entitlement.

## 18. Privacy

No child nickname/history, precise device location, raw integrity token, payment fact or other Household data.

## 19. Audit

Privileged/operator reads are audited. Consumer reads use minimal telemetry with decision/result categories and correlation.

## 20. UI screens and states

Candidates `OCL-P-001..004`, `OCL-P-017`, `OCL-P-023`, `OCL-P-033`; IDs remain pending Screen Catalogue. Trust Layer only.

## 21. Data read/write

Read published release/pack, effective decision, compatibility, recall and device content projections. No domain write; cache timestamp/version only.

## 22. Transaction boundary

Read evaluation uses one immutable source/version snapshot. No partial entitlement or pack mutation.

## 23. Local atomicity

Replace cached catalogue projection atomically; readers see old or new complete snapshot.

## 24. Idempotency

GET/read is deterministic for identical evaluation snapshot; refresh requests deduplicate by correlation/cache version.

## 25. Concurrency

Newer recall/revocation version wins. Independent entitlement source remains evaluated. Stale device status is labelled, not promoted.

## 26. API mapping

`API-OCL-FAM-001`, `API-OCL-FAM-002`, `API-OCL-FAM-008`; all are gaps/candidates.

## 27. Event mapping

Consumes `OfflinePackPublished/Paused/Revoked`, `PackUpdateAvailable`, effective entitlement and recall events.

## 28. Error and recovery

Map eligibility, compatibility, device and recall errors from `Error_Catalogue.csv`; refresh or show read-only cached status.

## 29. Telemetry

Allowed: outcome/source-category count, compatibility category, installed/update state, age bucket. Forbidden: child data, token, exact fingerprint.

## 30. NFR

Measure projection latency/cache age/payload size and correctness under multi-source/revocation races; targets remain `[MEASUREMENT REQUIRED]`.

## 31. Gherkin

`eligibility.feature`: multi-source allow, one-source expiry, incompatible app/device, changed Household/device/member revoke and recall.

## 32. Negative security

Forged role/device/source, cross-Household enumeration, stale recall downgrade and client-asserted ownership are denied.

## 33. Dependencies

Identity 1.1, Ownership 1.0, Published Release, compatibility policy, DeviceContentStatus and recall projection.

## 34. Owner Decisions

`OCL-OD-002`, `OCL-OD-023`, `OCL-OD-024`, `OCL-OD-026`.

## 35. Traceability

`OCL-P0-TR-001`; item coverage `OCL-REQ-001..OCL-REQ-016`; canonical P0 screen evidence is mapped to `F-026`.

## 36. Definition of Ready

Projection source precedence, reason allowlist, compatibility authority and Screen Catalogue mapping approved.

## 37. Definition of Done

Every pack state is explainable without creating rights; all alternative/security scenarios pass and stale/recall behavior is deterministic.
