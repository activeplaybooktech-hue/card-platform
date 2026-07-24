# UC-LINK-001.02 — Evaluate truth scope and safety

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
- Derived subflow: `UC-LINK-001.02`

## 3. Module owner

- Primary: `MOD-LINKER`
- Authoritative dependencies: `MOD-KNOW; MOD-SAFETY; MOD-RELEASE`

## 4. Actors

- Primary business actor: Caregiver receiving the result.
- Services: Linker, released relation projection and safety-rule evaluator.
- Safety/Knowledge reviewers author and approve upstream data, not runtime outcomes.

## 5. Goal

Classify an explicit released relation without widening its truth scope and block unsafe combinations before age/mode routing.

## 6. Trigger

`UC-LINK-001.01` supplies a normalized request with one coherent compatible released projection/rule tuple.

## 7. Preconditions

- Exact combination signature and version tuple are locked.
- Released relation/safety data is eligible and provenance-complete.
- No client truth/safety field is treated as authority.

## 8. Success postconditions

- One deterministic safety decision exists.
- If allowed, one released truth-scope classification is preserved.
- Outcome proceeds to age/mode routing or terminates as `SAFETY_BLOCKED`/`UNRESOLVED`.

## 9. Minimum guarantee on failure

- Unsafe content is not routed or played.
- Missing truth does not trigger AI generation or similarity inference.
- Client cannot override a safety decision.
- Session remains safely before Player.

## 10. Scope and out of scope

In scope: released safety evaluation, explicit relation lookup, truth-scope preservation and baseline result family. Out of scope: new scientific claims, authoring/approval, age wording, entitlement, Player and new production enum.

## 11. Main flow

1. Evaluate combination-level and relation-level released safety rules.
2. Record matched rule/version provenance.
3. If blocked, construct `SAFETY_BLOCKED` candidate and stop semantic routing.
4. Otherwise match exact explicit released relation.
5. If no relation matches, construct `UNRESOLVED`.
6. Read approved truth scope and evidence/review references.
7. Classify as factual, contextual or imaginary only as released.
8. Preserve qualifiers/conditions and pass allowed result to `UC-LINK-001.03`.

## 12. Alternative flows

- Contextual relation retains required qualifier in approved caregiver content.
- Imaginary relation remains explicitly imaginative.
- Multiple relation kinds may remain metadata under one baseline result until ODG-LINK-002.

## 13. Exception flows

- Missing safety rules/provenance: fail closed.
- Safety match: `LINKER_SAFETY_BLOCKED`.
- No released relation: `LINKER_UNRESOLVED`.
- Conflicting equally eligible relations: `LINKER_RESOLUTION_CONFLICT`.
- Client attempts safety override or relabel: deny and audit as appropriate.

## 14. Business Rules

- `BR-LINK-001` through `BR-LINK-007`.
- `BR-LINK-010`, `BR-LINK-012`, `BR-LINK-013`.
- `BR-ENT-008`.

## 15. Field validation

Safety/truth rule references and versions are required; `resolution_type` is limited to baseline values; safety-blocked candidate cannot contain playable episode; client truth labels are ignored/rejected.

## 16. Authorization and recent auth

Only allowlisted Linker service reads released projection/safety data. Caregiver can request/view safe result but cannot mutate truth/safety rules. No recent-auth for normal play.

## 17. Device requirements

Evaluation may be local only with a verified compatible pack. Client code cannot implement independent safety overrides.

## 18. Privacy

Rules use selected concepts, approved context and coarse age/mode fields only. No diagnosis, child score, raw media or behavioral profile.

## 19. Audit

Persist rule/relation versions, decision categories, correlation and safe references. Restricted safety details remain operator-only; Family output gets safe action wording.

## 20. UI screens and states

- `F-030`: factual/contextual/imaginary/unresolved/safety-blocked presentations.
- `O-008`: authoring/validation evidence, not runtime approval.
- No `WRONG_ANSWER` state or child paywall.

## 21. Data read/write

Read immutable projection, truth evidence references and safety rule set. Produce immutable SafetyDecision/TruthScopeDecision for ResolutionResult.

## 22. Transaction boundary

All decisions use one locked version tuple; persisted result/audit/outbox boundary is in `UC-LINK-001.04`.

## 23. Local atomicity

Safety and truth evaluation either completes with full provenance or produces no semantic success candidate.

## 24. Idempotency

Same combination and exact rule/projection tuple yields the same safety/truth candidate.

## 25. Concurrency

New safety release/recall cannot silently modify a locked result; incompatibility causes retry/mismatch. Applicable current recall wins before play handoff.

## 26. API mapping

Current POST exposes baseline resolution enum but not truth/safety provenance. Safety 200-enum versus 403-error behavior requires contract review.

## 27. Event mapping

Only final persisted `CardCombinationResolved` is a success domain event. Safety/unresolved telemetry is not a substitute for audit.

## 28. Error and recovery

`LINKER_UNRESOLVED`: change cards/approved caregiver fallback. `LINKER_SAFETY_BLOCKED`: safe alternative, no override. Missing rules/conflict: refresh coherent release or stop.

## 29. Telemetry

Allowed: result category, safety block category, rule/projection versions and correlation. Forbidden: restricted safety detail, raw child data and camera/public code.

## 30. NFR

Safety-first, deterministic, explainable via version provenance, no generative truth, no similarity truth and multi-topic.

## 31. Gherkin

`linker_factual.feature`, `linker_contextual.feature`, `linker_imaginary.feature`, `linker_unresolved.feature`, `linker_safety.feature`.

## 32. Negative security

- Client override of `SAFETY_BLOCKED` is denied.
- Draft/vector/AI candidate cannot become runtime truth.
- Age/language routing cannot bypass safety or widen truth.
- Restricted safety detail is not exposed.

## 33. Dependencies

Released relation projection, truth/evidence governance, safety rules, release compatibility and approved fallback content.

## 34. Owner Decisions

- `ODG-LINK-001`: RealityMode/imaginary confirmation.
- `ODG-LINK-002`: extended semantic types.
- `ODG-LINK-005`: valid relation without episode.

## 35. Traceability

`UC-LINK-001.02 → BR-LINK-001..007/010/012/013 → F-030/O-008 → factual/contextual/imaginary/unresolved/safety features → traceability CSV`.

## 36. Definition of Ready

- Truth/safety profile provenance contract reviewed.
- Safety precedence and safe UI wording reviewed by Safety.
- ODG-LINK-001/002 resolved before new mode/type implementation.

## 37. Definition of Done

- All baseline result branches and safety-negative scenarios are testable.
- No client bypass, runtime AI or truth widening remains.
- No production enum/schema/code changed in this task.
