# UC-LINK-001.01 — Normalize submitted selection and load relation projection

## 1. Metadata

- Status: `PROPOSED_DERIVATION`
- Phase: `PHASE_3_LINKER_CORE`
- Priority: `P0`
- Last updated: `2026-07-24`
- Production implementation: `NOT AUTHORIZED`

## 2. Capability, Feature and Use Case ID

- Capability: `CAP-07`
- Feature: `LINK-001`
- Parent Use Case: `UC-LINK-001`
- Derived subflow: `UC-LINK-001.01`

## 3. Module owner

- Primary: `MOD-LINKER`
- Authoritative dependencies: `MOD-SESSION; MOD-KNOW; MOD-RELEASE`

## 4. Actors

- Primary business actor: authorized Caregiver through current Play Session.
- Services: `MOD-SESSION`, `MOD-LINKER`, released projection reader.
- Operator/AI Agent is not a runtime actor.

## 5. Goal

Create one deterministic CombinationRequest from the exact submitted CardSelectionSet and load the exact compatible released relation/rule projection.

## 6. Trigger

Play Session in `CARD_RECOGNITION` invokes resolution for an immutable `CardSelectionSubmission`.

## 7. Preconditions

- Session and submitted selection identities/versions are present.
- Selection passed mapping, edition, recall, compatibility and approved constraint checks.
- Active release or verified offline pack context is explicit.
- Correlation/idempotency context is valid.

## 8. Success postconditions

- One immutable CombinationRequest and CombinationSignature exist for the exact input.
- Compatible released RelationProjection and LinkerRuleSet versions are locked for evaluation.
- No semantic result has yet been invented or inferred.

## 9. Minimum guarantee on failure

- No draft/incompatible projection is used.
- Session does not enter `COMBINATION_RESOLVED`.
- No `CardCombinationResolved`, episode, entitlement or ownership effect occurs.
- Safe retry/change-card/stop information is available.

## 10. Scope and out of scope

In scope: input validation, normalization, signature, projection/rule eligibility and version lock. Out of scope: truth/safety classification, age routing, Player, release authoring, graph build and OpenAPI/schema changes.

## 11. Main flow

1. Receive exact Session and CardSelectionSubmission references.
2. Authorize Session/resource scope and expected versions.
3. Read immutable ordered selections and validation provenance.
4. Verify approved grammar/profile versions when applicable.
5. Normalize stable card/concept/edition references.
6. Preserve deterministic order and approved roles.
7. Build CombinationSignature using the released normalization profile.
8. Load active release or verified offline context.
9. Load matching published RelationProjection and LinkerRuleSet.
10. Verify complete compatibility tuple and pass to `UC-LINK-001.02`.

## 12. Alternative flows

- Idempotent replay reuses the original normalized request/version tuple.
- Verified offline pack may supply projection when Phase 4 policy passes.
- Order-insensitive normalization may be used only if an approved grammar explicitly defines it.

## 13. Exception flows

- Stale/mutable selection: reject input.
- Missing or invalid grammar/constraint profile: fail closed.
- Draft/suspended projection: reject.
- Release/rule mismatch: `LINKER_RELEASE_MISMATCH`.
- Projection absent: `LINKER_RULES_NOT_AVAILABLE`.
- Multiple candidate normalization interpretations: `LINKER_RESOLUTION_CONFLICT`.

## 14. Business Rules

- `BR-LINK-001`, `BR-LINK-003`, `BR-LINK-008`.
- `BR-LINK-009`, `BR-LINK-011`, `BR-LINK-012`.
- `BR-SEL-001`, `BR-SEL-002`, `BR-SEL-006`.

## 15. Field validation

IDs are opaque/bounded; submitted version and complete ordered list are required; version fields use released values; no free-text role, client truth/safety or episode selection is accepted.

## 16. Authorization and recent auth

Backend verifies authenticated adult, exact authorized Session/Household/child context and service identity. No recent-auth is required for normal play, but scope is not inferred from client fields.

## 17. Device requirements

Online runtime requires no camera. Offline processing may run only with verified compatible pack data; device cannot substitute an unverified cache.

## 18. Privacy

CombinationRequest contains minimum stable references and age band needed for routing. It excludes camera frames, raw public codes, activation secret, child media, diagnosis and free-text child data.

## 19. Audit

Persist resolution-start evidence only when needed: Session/submission, projection/rule/release versions, service, correlation and outcome category. Do not log full card code or raw child data.

## 20. UI screens and states

- `F-030`: `RESOLVING` / canonical `LOADING`.
- `FA-LINK-001` remains source alias.
- `VERSION_MISMATCH` appears as safe blocking/recoverable guidance according to contract.

## 21. Data read/write

Read Session/submission snapshot and immutable published projections. Create request-scoped CombinationRequest/Signature. No graph or selection mutation.

## 22. Transaction boundary

Normalization and projection compatibility form one coherent evaluation snapshot. Persisted resolution transaction is owned by `UC-LINK-001.04`.

## 23. Local atomicity

The request is usable only when all input/version/compatibility checks pass. Partial normalization or partial projection load is not success.

## 24. Idempotency

Same Session/submission/version and idempotency intent returns the original normalization/projection tuple. Reused key with different fingerprint fails.

## 25. Concurrency

A newer selection, recall, release or projection version conflicts with the locked tuple; it cannot silently alter an in-flight decision.

## 26. API mapping

Current `POST /v1/card-combinations/resolve` is partial. Gap: submitted selection/version and projection/rule version context. Gap: `GET /v1/linker/rules/version`.

## 27. Event mapping

May emit internal audit/telemetry `LinkerResolutionStarted`; not required as domain event. No success event before persisted result.

## 28. Error and recovery

`LINKER_INPUT_INVALID`, `LINKER_RULES_NOT_AVAILABLE`, `LINKER_RELEASE_MISMATCH`, `LINKER_RESOLUTION_CONFLICT`. Reload coherent versions, change cards or stop; never choose a draft/random relation.

## 29. Telemetry

Allowed: outcome category, version compatibility category, duration and correlation. Forbidden: raw ordered public IDs, camera frame and child PII.

## 30. NFR

Deterministic, topic-agnostic, bounded input, no runtime AI, fail closed on missing provenance and observable without sensitive payloads.

## 31. Gherkin

`linker_versioning.feature`, `linker_factual.feature`, `multi_topic_regression.feature`.

## 32. Negative security

- Client cannot submit relation/truth/safety/episode authority.
- Draft/incompatible projection cannot be used.
- Public Card ID does not grant access.
- Vector similarity cannot select runtime truth.

## 33. Dependencies

CardSelectionSubmission, released normalization/grammar profiles, RelationProjection, LinkerRuleSet, release compatibility and Session authorization.

## 34. Owner Decisions

- `OD-023`, `OD-024`, `OD-025`.
- `ODG-LINK-006` for offline compatibility.

## 35. Traceability

`UC-LINK-001.01 → BR-LINK-001/003/008/009/011/012 → F-030/O-008 → linker_versioning/operator_linker → traceability CSV`.

## 36. Definition of Ready

- OD-023/024 resolved for production input contract.
- Projection/rule/version compatibility contract approved.
- Requester-safe authorization/error mapping reviewed.

## 37. Definition of Done

- Acceptance covers exact snapshot, released-only lookup, mismatch, conflict and no similarity truth.
- Provenance fields are contract-ready proposals.
- No production contract/code changed in this BA phase.
