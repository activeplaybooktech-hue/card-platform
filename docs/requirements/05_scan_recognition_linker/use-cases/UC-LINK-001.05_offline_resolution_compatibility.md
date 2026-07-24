# UC-LINK-001.05 — Resolve offline with compatible released rules

## 1. Metadata

- Status: `PROPOSED_DERIVATION`
- Phase: `PHASE_4_OFFLINE_AND_COMPATIBILITY`
- Priority: `P0`
- Last updated: `2026-07-24`
- Production implementation: `NOT AUTHORIZED`

## 2. Capability, Feature and Use Case ID

- Capability: `CAP-07`
- Feature: `LINK-001`
- Parent Use Case: `UC-LINK-001`
- Derived subflow: `UC-LINK-001.05`

## 3. Module owner

- Primary: `MOD-LINKER`
- Authoritative dependencies: `MOD-PACK; MOD-RELEASE; MOD-SAFETY; MOD-ENT; MOD-SESSION`

## 4. Actors

- Primary business actor: authorized Caregiver.
- Services/components: local Linker, pack registry/verifier, Offline License validator and Session owner.
- Offline Content owns activation/recall distribution; Linker only consumes the pinned context.

## 5. Goal

Produce the same deterministic Linker result offline using only exact released projections/rules/content in one active verified pack generation, or return an approved safe fallback/missing-data outcome.

## 6. Trigger

Session in `CARD_RECOGNITION` submits an immutable CardSelectionSubmission while offline.

## 7. Preconditions

- Exact submitted selection passed local mapping/edition/recall validation.
- OfflineScanLinkerContext is pinned and integrity/compatibility/access guards pass.
- Required relation, rule, safety, routing and fallback objects belong to the same active generation/release.

## 8. Success postconditions

- Deterministic ResolutionResult references exact pack/generation/manifest/verification and local rule/projection versions.
- Session transition/audit/event commit as in Phase 3.
- No network/provider/AI call or mixed-generation read occurs.

## 9. Minimum guarantee on failure

- No arbitrary relation/episode/fallback is selected.
- Safety/recall/access restrictions are not bypassed.
- Session does not enter playable state from incomplete data.
- Caregiver can change cards, use an approved local fallback or stop.

## 10. Scope and out of scope

In scope: active-generation context, exact rule/release compatibility, recall/access guards, missing-data classification, deterministic fallback and offline provenance. Out of scope: pack download/install/update, schema implementation, cross-pack behavior decision and Player/SCREEN_HANDOFF.

## 11. Main flow

1. Receive exact submitted selection and pinned OfflineScanLinkerContext.
2. Verify active generation/pointer and verification receipt are unchanged.
3. Apply highest trusted observed recall/revocation/minimum-safe versions.
4. Validate independent Offline License/effective access for exact capability.
5. Verify mapping, relation, rule, safety, routing, content and fallback versions form one release tuple.
6. Normalize combination using the bound local profile.
7. Evaluate safety/truth before age/mode using released local rules.
8. Resolve content availability and approved fallback from the same generation.
9. Compose deterministic ResolutionResult with offline provenance.
10. Persist/transition/audit/event atomically under Phase 3 rules.

## 12. Alternative flows

- No relation entry but complete released lookup: `UNRESOLVED` plus approved local fallback.
- Valid semantic relation but no episode: preserve type and use approved fallback/stop according to ODG-LINK-005.
- Reconnect creates a new context only after reconciliation.

## 13. Exception flows

- Required object absent: `LINKER_OFFLINE_DATA_MISSING`.
- Rule/projection/release mismatch: `LINKER_RELEASE_MISMATCH`.
- Recall/revocation blocks: safety/access block with exact-scope action.
- Integrity/verification conflict: fail closed.
- Cross-pack/multi-release selection: block pending ODG-OFF-003.
- No approved fallback: natural safe stop; no generation.

## 14. Business Rules

- `BR-LINK-001` through `BR-LINK-019`.
- `BR-OFFRUN-001`, `BR-OFFRUN-002`, `BR-OFFRUN-004`, `BR-OFFRUN-006`, `BR-OFFRUN-007`, `BR-OFFRUN-008`.
- `BR-RECALL-001`, `BR-RECALL-002`, `BR-RECALL-004`.
- `BR-INTEGRITY-001`, `BR-INTEGRITY-003`.

## 15. Field validation

Pack/generation/pointer, manifest/file-set/verification, mapping/status, relation/rule/safety/routing/fallback, recall/access and Session/submission versions are required. Contradictory or missing combinations are rejected.

## 16. Authorization and recent auth

Authorized adult/Session scope and independent local access decision are required. Linker does not issue Offline License or grant rights. No recent-auth for normal play; recovery may leave Child Play for adult flow.

## 17. Device requirements

Atomic active-pack reader, immutable object access, verification receipt, local rule evaluator, recall/trust and Offline License validators. No provider credentials/routes.

## 18. Privacy

Use minimum age band and stable references only. No raw child history, media, public code, license token, raw path or device fingerprint in result/log.

## 19. Audit

Record result category and exact pack/generation/manifest/verification/release/projection/rule/recall/access versions with correlation/idempotency; retention follows approved bounded policy.

## 20. UI screens and states

- `F-030`: usable local result, offline loading, version mismatch, recall/safety block, missing-data and approved fallback.
- `F-028/F-029`: source of locally validated selection.
- Child UI receives safe projection only; F-026 owns pack recovery.

## 21. Data read/write

Read pinned active generation, immutable local projections/rules/content, recall/access and Session. Write ResolutionResult/Session transition/audit/outbox atomically if success.

## 22. Transaction boundary

All reads use one pinned OfflineScanLinkerContext. Persisted result transaction revalidates active pointer and monotonic safety/access versions before commit.

## 23. Local atomicity

No mixed tuple is observable. Missing mandatory provenance/audit prevents result commit.

## 24. Idempotency

Same complete offline determinism key returns the same ResolutionResult and event identity. Same key/different tuple conflicts.

## 25. Concurrency

Pack activation/rollback, recall/revocation, license replacement or Session change before commit causes safe conflict/re-evaluation. Active Session generation remains pinned per OCL policy.

## 26. API mapping

Offline resolution uses no HTTP route. Reconnect rule/version and trust/recall reconciliation depend on accepted versioned gaps such as `GET /v1/linker/rules/version` and the Offline Content device trust projection contract.

## 27. Event mapping

`CardCombinationResolved` includes offline pack/generation/manifest/verification provenance. Existing Pack activation/recall events are consumed, not re-emitted by Linker. Missing-data presentation is telemetry/audit, not a fake domain success.

## 28. Error and recovery

Mismatch/missing/integrity: use only compatible active fallback or stop. Recall: exact severity/scope. Access denial: adult-safe path. No random retry, mixed release or generated content.

## 29. Telemetry

Allowed: offline result/missing/mismatch/fallback categories, safe version refs, latency, correlation. Forbidden: child data, card/public identifiers, raw paths, signature/key/license details.

## 30. NFR

Deterministic, one-generation coherent, crash-safe read, no network dependency for eligible local content, privacy-minimized and child-safe.

## 31. Gherkin

`linker_offline.feature`, `offline_release_compatibility.feature`, `offline_recall.feature`, `offline_missing_data.feature`.

## 32. Negative security

- Staging/quarantine/LKG cannot be read as active.
- Cached allow cannot beat observed recall/revocation.
- Missing safety/rule data cannot be treated as allow.
- Client cannot choose arbitrary generation/version.
- No runtime AI/provider, rights grant or cross-pack inference.

## 33. Dependencies

Signed Offline baseline, InstalledPack active pointer/verification, Offline License/access, recall/trust reconciliation, Phase 3 ResolutionResult and Session atomic handoff.

## 34. Owner Decisions

- `OD-021`, `ODG-LINK-004`, `ODG-LINK-005`.
- `ODG-OFF-001`, `ODG-OFF-002`, `ODG-OFF-003`.
- `ODG-LINK-006` receives exact-binding treatment from signed Offline baseline; contract gap remains.

## 35. Traceability

`UC-LINK-001.05 → BR-LINK-001/008/014..019; BR-OFFRUN-001/007/008; BR-RECALL-001 → F-030 → offline Linker/compatibility/recall/missing-data features → traceability CSV`.

## 36. Definition of Ready

- Versioned manifest/local-projection contract accepts exact semantic bindings.
- Recall/trust/access reconciliation contract assigned.
- ODG-LINK-005 and ODG-OFF-001..003 resolved where they affect production behavior.

## 37. Definition of Done

- Active/missing/mismatch/recall/fallback/replay scenarios are testable.
- Same tuple produces same offline result and no mixed generation path exists.
- No production offline/runtime/contract code changed in this BA task.
