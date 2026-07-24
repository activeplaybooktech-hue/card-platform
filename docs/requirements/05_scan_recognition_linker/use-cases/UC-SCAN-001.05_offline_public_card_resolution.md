# UC-SCAN-001.05 — Resolve a physical card from verified local mapping

## 1. Metadata

- Status: `PROPOSED_DERIVATION`
- Phase: `PHASE_4_OFFLINE_AND_COMPATIBILITY`
- Priority: `P0`
- Last updated: `2026-07-24`
- Production implementation: `NOT AUTHORIZED`

## 2. Capability, Feature and Use Case ID

- Capability: `CAP-07`
- Feature: `SCAN-001`
- Parent Use Case: `UC-SCAN-001`
- Derived subflow: `UC-SCAN-001.05`

## 3. Module owner

- Primary: `MOD-SCAN`
- Authoritative dependencies: `MOD-PACK; MOD-PHYSICAL; MOD-RELEASE; MOD-SAFETY`

## 4. Actors

- Primary: authorized Caregiver.
- Services/components: local decoder, device pack registry/verifier and local mapping/status projections.
- ChildProfile is context only and is not an Auth User.

## 5. Goal

Resolve a decoded Public Card ID or local manual selection without network, using only one active verified pack generation and its compatible mapping/edition/recall projections.

## 6. Trigger

Caregiver scans a physical card or opens manual selection while the network is unavailable or an offline flow is explicitly active.

## 7. Preconditions

- Camera lifecycle/privacy guards pass for scan path.
- Device has exactly one relevant `ACTIVE` verified pack generation.
- OfflineScanLinkerContext pins pack/generation/manifest/version tuple.
- Local mapping/status objects verify against the active manifest.
- Highest trusted observed recall/revocation state is available.

## 8. Success postconditions

- Public reference resolves to an opaque PhysicalCardID, Card Master/version and Physical Edition reference.
- Edition/status/recall/compatibility checks pass for the exact local context.
- Validated selection records local mapping, pack, generation and version provenance.

## 9. Minimum guarantee on failure

- No guessed PhysicalCardID or usable selection is created.
- No camera frame is retained/uploaded.
- No ownership/entitlement changes.
- Caregiver can use verified local manual selection, another card or stop.

## 10. Scope and out of scope

In scope: local decode-to-mapping lookup, integrity/version binding, edition/recall/compatibility and local manual fallback. Out of scope: downloading/updating pack, defining final mapping schema/signature policy, online lookup, Linker semantics and Player.

## 11. Main flow

1. Pin exact active pack generation and verification receipt.
2. Decode candidate locally without frame persistence.
3. Normalize public reference using the released profile.
4. Look up candidate in the active generation’s verified mapping object.
5. Verify mapping object identity, digest, schema and release binding.
6. Read the matching local Physical Edition/status projection.
7. Apply highest trusted observed exact-scope recall/suspension.
8. Validate physical/digital release compatibility.
9. Create validated recognition result with offline provenance.
10. Add through the same CardSelectionSet version/duplicate rules as online selection.

## 12. Alternative flows

- Local manual library uses the same active generation and status/recall checks.
- A previously selected verified local card can be reloaded only from the exact current authorized context.
- Online retry occurs only after connection and builds a new coherent evaluation context.

## 13. Exception flows

- Mapping absent/ambiguous: `OFFLINE_MAPPING_NOT_AVAILABLE`.
- Mapping/object digest invalid: `OFFLINE_MAPPING_INTEGRITY_FAILED`.
- Edition/status projection absent: `LINKER_OFFLINE_DATA_MISSING`.
- Exact recall applies: `CARD_EDITION_RECALLED`/`OFFLINE_PACK_RECALLED`.
- Release versions mismatch: `LINKER_RELEASE_MISMATCH`.
- Active generation unavailable or not verified: fail closed.

## 14. Business Rules

- `BR-SCAN-001` through `BR-SCAN-005`.
- `BR-SCAN-006`, `BR-ENT-001`, `BR-ENT-008`.
- `BR-OFFRUN-001`, `BR-OFFRUN-004`, `BR-OFFRUN-007`.
- `BR-RECALL-001`, `BR-INTEGRITY-001`, `BR-INTEGRITY-003`.

## 15. Field validation

Mapping key/profile, opaque IDs, mapping/status/schema/release/manifest versions and object digest are required. Client-supplied ownership, release override or unverified path is rejected.

## 16. Authorization and recent auth

Caregiver must be authorized for exact Session/Household/child context. Device-local pack read is constrained to the active verified generation. No recent-auth for recognition; adult access recovery remains separate.

## 17. Device requirements

Local decoder, verified InstalledPack active pointer, immutable object reader and recall/trust projection reader. No direct provider call or background camera.

## 18. Privacy

Frame remains transient. Full public identifier is not logged. Local pack contains released mapping data only, not claimant/Household/child history or activation secret.

## 19. Audit

Persist only safe mapping/card/edition refs, pack/generation/manifest/verification and recall versions, outcome category and correlation when business/safety evidence is required.

## 20. UI screens and states

- `F-028`: `OFFLINE`, local recognized, missing mapping, integrity/version block and recall.
- `F-029`: verified local manual catalogue/empty/missing data.
- No technical checksum/signature detail or child paywall.

## 21. Data read/write

Read active pack pointer, verification receipt, local mapping/status/recall projections. Create ephemeral validated result; persist only through CardSelectionSet mutation.

## 22. Transaction boundary

Mapping/status/recall evaluation uses one immutable OfflineScanLinkerContext. Selection commit rechecks the same active pointer/version and recall guard.

## 23. Local atomicity

Mapping, edition, recall and compatibility either all pass for one tuple or no usable selection is created.

## 24. Idempotency

Same normalized public reference and exact offline tuple returns the same mapping outcome. Selection mutation follows existing idempotency/correlation rules.

## 25. Concurrency

Pack activation, rollback or newer recall observed before selection commit causes conflict/re-evaluation. No mixed generation read.

## 26. API mapping

No HTTP call is required for local resolution. Online `GET /v1/public-cards/{publicId}` remains a gap. Device trust/recall reconciliation belongs to Offline Content versioned contract gaps.

## 27. Event mapping

Recognition remains local signal/telemetry until a selection mutation commits. `CardSelectionUpdated` includes safe offline context provenance if persisted. Do not duplicate Pack/Recall domain events.

## 28. Error and recovery

Missing mapping: local manual/another card. Integrity or version mismatch: fail closed and use trusted recovery. Recall: safe guidance. No fallback guesses or cached stale allow.

## 29. Telemetry

Allowed: local/online source category, mapping outcome, pack/generation/version categories and correlation. Forbidden: frame, full code, child PII, raw paths, signature/key/license token.

## 30. NFR

Deterministic, offline-capable, one-generation coherent, privacy-preserving, fail closed and topic-agnostic.

## 31. Gherkin

`offline_public_card_mapping.feature`, `offline_release_compatibility.feature`, `offline_recall.feature`.

## 32. Negative security

- Staging/LKG/unverified object cannot satisfy local mapping.
- Tampered mapping cannot establish PhysicalCardID.
- Stale cached allow cannot beat observed recall.
- Public ID/pack bytes cannot grant rights.
- Client cannot choose arbitrary release/generation.

## 33. Dependencies

Offline Content signed manifest/active generation, local mapping contract, Physical Edition/status projection, recall/trust projection, Session/selection and privacy controls.

## 34. Owner Decisions

- `OD-021`: final public metadata cache trust profile.
- `ODG-OFF-001`: mapping coverage/final contract.
- `ODG-OFF-002`: recall freshness/disconnected policy.

## 35. Traceability

`UC-SCAN-001.05 → BR-SCAN-001/004/005/006; BR-OFFRUN-001/007; BR-RECALL-001 → F-028/F-029 → offline mapping/compatibility/recall features → traceability CSV`.

## 36. Definition of Ready

- Versioned mapping/status pack contract and integrity binding reviewed.
- OD-021/ODG-OFF-001 resolved before production mapping implementation.
- Recall/trust reconciliation contract assigned.

## 37. Definition of Done

- Verified/missing/tampered/recalled/mismatched local mapping scenarios are testable.
- No mapping/rights/privacy bypass remains.
- No production contract/storage/scanner code changed by this BA task.
