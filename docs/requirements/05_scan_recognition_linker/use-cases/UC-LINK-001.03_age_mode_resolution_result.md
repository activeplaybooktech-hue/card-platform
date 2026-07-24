# UC-LINK-001.03 — Route age/mode and compose ResolutionResult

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
- Derived subflow: `UC-LINK-001.03`

## 3. Module owner

- Primary: `MOD-LINKER`
- Authoritative dependencies: `MOD-KNOW; MOD-SAFETY; MOD-CONTENT; MOD-ENT`

## 4. Actors

- Primary: authorized Caregiver.
- Services: Linker, released route/content projections and Entitlement decision service when policy requires.
- ChildProfile provides minimal age-band context, not authentication.

## 5. Goal

Select an approved age/mode/language presentation after truth/safety and compose a typed ResolutionResult without conflating truth, content availability or access.

## 6. Trigger

`UC-LINK-001.02` returns safety-allowed truth candidate, `UNRESOLVED` or `SAFETY_BLOCKED`.

## 7. Preconditions

- Truth/safety decision and provenance are complete.
- Age band and learning/language modes come from authorized Session context.
- RealityMode is used only after its contract is approved.
- Released route/content manifest versions are compatible.

## 8. Success postconditions

- ResolutionResult contains baseline semantic type, routing decision, availability/access axes, approved fallback and complete version provenance.
- No Player starts automatically.
- Result is ready for atomic persistence/handoff.

## 9. Minimum guarantee on failure

- Truth/safety outcome remains unmodified.
- No generated wording/episode is created.
- No entitlement/ownership is granted.
- Safe caregiver path allows changing cards or stopping.

## 10. Scope and out of scope

In scope: post-truth age/mode/language routing, result composition, content/access separation and fallback reference. Out of scope: deciding RealityMode policy, new enums, entitlement implementation, episode playback and `SCREEN_HANDOFF`.

## 11. Main flow

1. Accept immutable truth/safety candidate.
2. If safety blocked or unresolved, select only approved safe fallback content/version.
3. Otherwise validate authorized age band and learning/language mode.
4. Resolve canonical RealityMode only if approved.
5. Select a compatible released route without widening truth or weakening safety.
6. Evaluate compatible content/episode availability as a separate axis.
7. Obtain/reference effective access decision when approved policy requires.
8. Compose ResolutionResult with all input/decision/release versions.
9. Pass immutable result candidate to `UC-LINK-001.04`.

## 12. Alternative flows

- Valid semantic relation with no episode preserves semantic result and uses approved caregiver fallback.
- Entitlement unavailable preserves semantic result but blocks content start through adult-safe access path.
- Contextual result may ask for another action/card using released copy.

## 13. Exception flows

- No eligible age/mode route: proposed `LINKER_AGE_MODE_BLOCKED`, not a false/unresolved rewrite.
- Missing content: `LINKER_CONTENT_NOT_AVAILABLE`.
- Missing RealityMode contract: do not invoke `select-mode`.
- Incompatible route/content version: `LINKER_RELEASE_MISMATCH`.
- No approved fallback: fail closed.

## 14. Business Rules

- `BR-LINK-002`, `BR-LINK-004` through `BR-LINK-008`.
- `BR-LINK-010` through `BR-LINK-013`.
- `BR-ENT-001`, `BR-OBS-002`.

## 15. Field validation

Baseline enum only; age/mode/language/profile versions required; episode/fallback references must belong to compatible release; safety-blocked/unresolved cannot contain playable generated episode; access result cannot be client-authored.

## 16. Authorization and recent auth

Backend binds Session, ChildProfile scope and effective access. Normal play does not require recent-auth; any adult commerce/activation path remains outside child surface and module.

## 17. Device requirements

No camera required. Offline route/content references must be in the verified active pack; no network/provider call from client.

## 18. Privacy

Use coarse age band and approved Session modes only. Do not use date of birth, diagnosis, child score, free text, precise location or advertising profile.

## 19. Audit

Record selected route/content/access decision references and version provenance, not raw child data or secrets. Exact retention waits for ODG-LINK-004/Privacy approval.

## 20. UI screens and states

- `F-030`: resolving, factual, contextual, imaginary, unresolved, safety-blocked and version mismatch.
- User copy distinguishes imagination; no technical IDs, wrong-answer message, paywall or autoplay.
- `F-031` and `SCREEN_HANDOFF` remain Play Session.

## 21. Data read/write

Read released route/content manifest and effective-access decision reference. Create immutable ResolutionResult candidate. No ownership/entitlement mutation.

## 22. Transaction boundary

Composition uses one coherent version tuple. Persist/Session transition/event occurs in `UC-LINK-001.04`.

## 23. Local atomicity

Result candidate is complete only when semantic, safety, routing, availability/access and provenance combinations are internally consistent.

## 24. Idempotency

Same complete determinism key returns the same selected route, episode/fallback references and semantic result.

## 25. Concurrency

Content manifest, entitlement or release version changes cause re-evaluation/conflict according to approved policy; they do not rewrite historical result provenance.

## 26. API mapping

Current POST lacks learning/reality mode, route/content/access decision and complete provenance. `select-mode` gap is blocked by ODG-LINK-001.

## 27. Event mapping

Final event needs resolution/routing/content/access/version provenance. No separate event is created merely for UI mode choice unless a durable domain state changes.

## 28. Error and recovery

Age/mode unavailable: change approved context/cards or stop. Content unavailable: approved caregiver fallback. Access unavailable: adult-safe path, no child paywall. Release mismatch: refresh/verified fallback.

## 29. Telemetry

Result/routing/availability categories and safe versions only. No raw child data, entitlement secret or free-text fallback.

## 30. NFR

Deterministic, age-minimal, truth-preserving, safety-preserving, accessible, multi-topic and no runtime generation/autoplay.

## 31. Gherkin

`linker_contextual.feature`, `linker_imaginary.feature`, `linker_unresolved.feature`, `linker_safety.feature`, `linker_versioning.feature`.

## 32. Negative security

- Client cannot change age/mode to bypass safety.
- Missing entitlement cannot be converted to ownership.
- Child surface does not expose commerce/paywall.
- No unapproved episode/fallback or runtime AI.

## 33. Dependencies

Truth/Safety decisions, age/mode/language profiles, RealityMode decision, content manifest, effective-entitlement service and approved fallback catalogue.

## 34. Owner Decisions

- `OD-024`, `OD-025`.
- `ODG-LINK-001`, `ODG-LINK-002`, `ODG-LINK-003`, `ODG-LINK-005`.

## 35. Traceability

`UC-LINK-001.03 → BR-LINK-002/004..013; BR-ENT-001; BR-OBS-002 → F-030 → Linker result features → traceability CSV`.

## 36. Definition of Ready

- RealityMode, extended-type, entitlement-sequence and no-episode decisions resolved.
- Approved age/mode/language and fallback profiles exist.
- Result contract compatibility reviewed.

## 37. Definition of Done

- Routing after truth/safety is testable.
- Semantic, availability and access axes remain separate.
- No production contract/code or owner decision is silently changed.
