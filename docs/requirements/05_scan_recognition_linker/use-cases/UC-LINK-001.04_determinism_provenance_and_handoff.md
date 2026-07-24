# UC-LINK-001.04 — Persist deterministic result and provenance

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
- Derived subflow: `UC-LINK-001.04`

## 3. Module owner

- Primary: `MOD-LINKER`
- Authoritative dependencies: `MOD-SESSION; MOD-AUDIT; MOD-RELEASE`

## 4. Actors

- Primary business actor: authorized Caregiver awaiting result.
- Services: Linker command handler, Session state owner and audit/outbox.
- Client, operator and AI Agent cannot publish the result event directly.

## 5. Goal

Persist one immutable reproducible ResolutionResult, transition the Session and emit provenance-complete `CardCombinationResolved` exactly once.

## 6. Trigger

`UC-LINK-001.03` supplies a complete internally consistent ResolutionResult candidate and deterministic input fingerprint.

## 7. Preconditions

- Session remains in `CARD_RECOGNITION` at expected version.
- Exact submitted selection and coherent release/rule tuple remain valid.
- Correlation/idempotency context and mandatory audit/outbox are available.

## 8. Success postconditions

- Immutable ResolutionResult is persisted.
- Session is `COMBINATION_RESOLVED`.
- One audit/outbox record and one logically unique `CardCombinationResolved` exist.
- Retry returns the same result/reference.

## 9. Minimum guarantee on failure

- No partial result, Session transition or success event commits.
- Session remains before `COMBINATION_RESOLVED`.
- No episode autoplays and no rights change.
- Safe retry can recover from ambiguous timeout.

## 10. Scope and out of scope

In scope: deterministic identity, persistence, atomic Session transition, event/audit provenance and replay. Out of scope: Player, episode start, `SCREEN_HANDOFF`, event schema editing and retention-period approval.

## 11. Main flow

1. Re-authorize exact Session/submission/result candidate.
2. Recheck critical release/recall/compatibility versions.
3. Compute/verify deterministic input fingerprint.
4. Detect prior idempotent committed result.
5. Persist immutable ResolutionResult and full provenance.
6. Transition Session `CARD_RECOGNITION → COMBINATION_RESOLVED`.
7. Append audit/outbox and idempotency outcome in the same atomic boundary.
8. Publish logically one `CardCombinationResolved`.
9. Return requester-safe result projection to F-030.

## 12. Alternative flows

- Replay after commit returns original result with no second event.
- Event delivery retry is deduplicated by event ID.
- Safe read uses proposed `GET /v1/linker/resolutions/{id}` after authorization.

## 13. Exception flows

- Session/selection/release changed: conflict, no commit.
- Same idempotency key with different fingerprint: conflict.
- Audit/outbox failure: roll back.
- Determinism collision or multiple eligible results: `LINKER_RESOLUTION_CONFLICT`.
- Provenance missing: fail closed.

## 14. Business Rules

- `BR-LINK-006` through `BR-LINK-008`.
- `BR-LINK-011`, `BR-LINK-012`, `BR-LINK-013`.
- `BR-OBS-002`, `BR-SEL-001`, `BR-SEL-005`.

## 15. Field validation

Resolution/event IDs, versions, fingerprint, Session/submission, baseline type, release/projection/rule/safety/routing references, correlation and idempotency context are required. Contradictory result combinations are rejected.

## 16. Authorization and recent auth

Backend verifies authorized Session context and allowlisted service identities. Read result is scoped to the same authorized Household/Session. No client event append can bypass command authorization.

## 17. Device requirements

Device may cache only requester-safe result per approved retention/offline policy. It cannot modify provenance or invent a newer result.

## 18. Privacy

Persist only minimum family/runtime references. No camera frame, public code, activation secret, raw child data, diagnosis, free-text child note or restricted safety details.

## 19. Audit

Audit includes actor/service, action, Session/submission/result refs, exact versions, decision categories, correlation/idempotency and success/failure. Retention is blocked by ODG-LINK-004.

## 20. UI screens and states

- `F-030`: loading then typed success/fallback/block/mismatch.
- On failure, explain next action and that no play/rights change occurred.
- `SCREEN_HANDOFF` is not entered here.

## 21. Data read/write

Read locked Session/submission/version tuple. Write ResolutionResult, Session transition, audit/outbox and idempotency record atomically.

## 22. Transaction boundary

Result persistence, Session transition, audit, outbox and idempotency outcome are one transaction or equivalent durable atomic workflow.

## 23. Local atomicity

No partial success is observable. Mandatory audit/outbox failure cancels the business transition.

## 24. Idempotency

Stable key plus request fingerprint returns original committed result. Different fingerprint with reused key fails. Event consumers deduplicate by event ID.

## 25. Concurrency

One winner per Session/submission/determinism key. Losing resolution receives authorized current state/result without overwriting history.

## 26. API mapping

Gap: `GET /v1/linker/resolutions/{id}`. Current POST lacks resolution ID/version and provenance. Future POST/commands require idempotency/correlation.

## 27. Event mapping

Existing `CardCombinationResolved` remains canonical but payload schema is insufficient. Required future fields are documented in Linker_Resolution_Model.md; no schema change here.

## 28. Error and recovery

`LINKER_RELEASE_MISMATCH`, `LINKER_RESOLUTION_CONFLICT`, `LINKER_AUDIT_WRITE_FAILED`, Session/version conflict. Retry with same idempotency key after timeout; refresh coherent versions otherwise.

## 29. Telemetry

Allowed: result category, latency, replay/conflict category, version IDs and correlation. Forbidden: raw child/card/secret payload and full fallback text.

## 30. NFR

Exactly-once business effect, at-least-once event delivery with dedupe, deterministic replay, append-only provenance and privacy-minimized observability.

## 31. Gherkin

`linker_versioning.feature`, `linker_safety.feature`, `linker_unresolved.feature`.

## 32. Negative security

- Client cannot append forged success event.
- Missing audit cannot be bypassed.
- Stale result cannot overwrite newer Session state.
- Safety result cannot contain playable episode.
- Result read cannot cross Household scope.

## 33. Dependencies

Session optimistic versioning, immutable selection submission, idempotency store, audit/outbox, event envelope and release/provenance contracts.

## 34. Owner Decisions

- `OD-025`: deterministic diversity seed.
- `ODG-LINK-004`: resolution/audit retention.
- Contract owner decision for safety HTTP/result mapping.

## 35. Traceability

`UC-LINK-001.04 → BR-LINK-006/007/008/011/012/013; BR-OBS-002 → F-030 → linker_versioning/safety/unresolved → traceability CSV`.

## 36. Definition of Ready

- Determinism/provenance/event contract reviewed.
- Retention approved before production configuration.
- Session atomic transition and idempotency ownership assigned.

## 37. Definition of Done

- Replay, race, audit rollback and provenance scenarios are specified.
- Current event-schema gap is explicit.
- No production contract, persistence or runtime code is changed by this task.
