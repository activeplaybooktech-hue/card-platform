# Linker Resolution Model — Phase 3

- Status: `DRAFT_FOR_OWNER_REVIEW`
- Phase: `PHASE_3_LINKER_CORE`
- Canonical Use Case: `UC-LINK-001`
- Feature: `LINK-001`
- Primary owner: `MOD-LINKER`
- Dependencies: `MOD-SESSION; MOD-KNOW; MOD-SAFETY; MOD-RELEASE; MOD-CONTENT; MOD-ENT; MOD-AUDIT`
- Production implementation: `NOT AUTHORIZED`
- Last updated: `2026-07-24`

## 1. Purpose

Đặc tả deterministic Linker pipeline từ immutable submitted CardSelectionSet tới auditable ResolutionResult. Linker phân giải bằng released relation projection; không decode camera, không cấp ownership/entitlement, không sinh AI runtime và không phát episode.

## 2. Runtime sequence

```text
CardSelectionSubmitted / exact submitted snapshot
        ↓
Validate selection, grammar and version context
        ↓
Normalize to CombinationRequest + CombinationSignature
        ↓
Load compatible released RelationProjection + LinkerRuleSet
        ↓
Evaluate safety
        ↓
Evaluate released truth scope
        ↓
Route approved age / learning mode / reality mode / language variant
        ↓
Evaluate separate content/access availability axes
        ↓
Create immutable deterministic ResolutionResult
        ↓
Persist result + audit/outbox + CardCombinationResolved
        ↓
Play Session enters COMBINATION_RESOLVED
```

`SCREEN_HANDOFF`, Player, replay, real-world activity and summary belong to Play Session.

## 3. Inputs

Required logical inputs:

- exact Session ID/state/version authorized for resolution;
- selection-set ID, submission ID and immutable submitted version;
- ordered validated selections and immutable source provenance;
- approved role/grammar and constraint profile versions when applicable;
- normalized card/concept/edition references and validation versions;
- age band;
- learning mode;
- canonical RealityMode only after owner approval;
- language mode;
- active release ID or verified offline pack/release context;
- relation projection, Linker rule, safety and routing profile versions;
- idempotency and correlation context.

Client-supplied relation, truth label, safety allow, episode ID, ownership or entitlement assertion is never authoritative.

## 4. CombinationRequest and signature

`CombinationRequest` is an immutable evaluation input derived from the submitted selection snapshot. It records the exact versions used and excludes camera/frame data.

`CombinationSignature` is deterministic for:

```text
ordered normalized selections
+ approved semantic role assignments
+ grammar/normalization versions
```

Age/mode/language/release are part of the resolution determinism key but not necessarily part of the semantic combination identity. A future contract task must preserve that distinction.

No role is inferred while OD-023 remains open.

## 5. Pipeline invariants

1. Only exact submitted selection versions are accepted.
2. Only compatible released relation/rule projections are read.
3. Safety is evaluated before age/mode routing.
4. Truth is derived only from released explicit relations.
5. Vector similarity never decides runtime truth.
6. `IMAGINARY` is explicitly distinguished from factual reality.
7. Client cannot override `SAFETY_BLOCKED`.
8. `UNRESOLVED` never calls runtime AI generation.
9. Same deterministic input tuple returns the same semantic result and selected released references.
10. No arbitrary candidate is selected on an unresolved tie.
11. Resolution provenance is complete enough to reproduce the decision.
12. Child Runtime has no `WRONG_ANSWER`, paywall or autoplay behavior.

## 6. Resolution state model

Baseline states are preserved:

```text
IDLE
  → VALIDATING_SELECTION
  → LOADING_RULES
  → RESOLVING
  → FACTUAL
    | CONTEXTUAL
    | IMAGINARY
    | UNRESOLVED
    | SAFETY_BLOCKED
    | VERSION_MISMATCH
  → CLOSED
```

`VALIDATING_SELECTION`, `LOADING_RULES`, `IDLE` and `CLOSED` are additive internal proposals. Existing catalogue states remain canonical until approved.

Availability outcomes such as `CONTENT_NOT_AVAILABLE`, `ENTITLEMENT_REQUIRED` and `OFFLINE_DATA_MISSING` must not silently become new `resolution_type` values. They remain proposed orthogonal state/reason fields pending owner and contract review.

## 7. ResolutionResult logical model

| Field family | Minimum logical content | Invariant |
|---|---|---|
| Identity | Resolution ID; immutable result version | Stable and replay-safe |
| Session/selection | Session ID/version; selection set/submission/submitted version | Exact accepted snapshot |
| Combination | Signature; normalization/grammar versions; ordered safe concept/slot refs | Deterministic and topic-agnostic |
| Semantic outcome | Baseline `resolution_type`; relation kind if separately approved; truth-scope ref | Never client-authored |
| Safety | Decision; matched released rule refs; safe action category | Block supersedes routing/play |
| Routing | Age band; learning/reality/language inputs; selected route/profile versions | Happens after truth/safety |
| Content availability | Compatible released episode/content ref or explicit unavailable reason | Separate from semantic truth |
| Access | Effective-entitlement decision reference if required | Separate service decision; no rights granted |
| Fallback | Approved caregiver fallback ref/text version; no generated text | Required for unresolved/block/no-content paths |
| Release provenance | Release; projection; rule; safety; routing; content manifest versions | Complete exact version tuple |
| Determinism | Input fingerprint; deterministic decision/tie-break profile; OD-025 seed if approved | Same tuple, same result |
| Audit | Actor/service; occurred time; correlation; idempotency; evaluation/audit refs | No raw child data or camera frame |

The current `CardCombinationResolved` schema provides only Session, concept IDs, resolution type and nullable episode ID; it does not satisfy this provenance model.

## 8. Resolution type

Production baseline remains exactly:

- `FACTUAL`
- `CONTEXTUAL`
- `IMAGINARY`
- `UNRESOLVED`
- `SAFETY_BLOCKED`

`CONDITIONAL`, `PROCESS`, `SEQUENCE`, access/availability and operational failure proposals are documented in `Resolution_Type_Proposal.md`; they are not production enum changes.

## 9. Safety and truth

- Applicable safety block wins over factual/contextual/imaginary candidates.
- Safety rules are released/versioned and must be compatible with the projection.
- Truth scope cannot be broadened by age, mode, language or fallback copy.
- Safety and truth decisions retain source rule/relation versions.
- Restricted safety detail is not exposed to Family UI.

## 10. Age/mode routing

Age/mode/language routing selects only among released variants already consistent with truth and safety. A missing eligible route cannot trigger generated content.

Current sources do not define canonical RealityMode. The golden `FACT` value, SessionPlan learning modes and F-030 “reality mode” are not silently merged. `ODG-LINK-001` blocks that contract.

## 11. Content and entitlement boundary

Semantic resolution, content availability and effective access are independent decisions.

- Linker may reference compatible released content/fallback.
- `MOD-CONTENT`/release manifest determines content availability.
- `MOD-ENT` determines effective access.
- Linker does not grant ownership or entitlement.
- A public/physical card identifier is never access proof.
- A child-facing surface must not show a direct paywall.

The order of effective-entitlement evaluation relative to semantic resolution requires `ODG-LINK-003`. Until approved, documentation must not claim one sequencing policy as production behavior.

## 12. Determinism

Minimum determinism key:

```text
combination_signature
+ selection submitted version
+ age band
+ learning mode
+ reality mode when approved
+ language mode
+ release ID
+ relation projection version
+ Linker rule version
+ safety profile version
+ age/mode route profile version
+ content availability manifest version
+ offline pack version when applicable
+ deterministic diversity seed/profile when approved
```

For the same complete key:

- semantic result, relation reference, fallback version and selected episode reference are identical;
- idempotent replay returns the same ResolutionResult ID/version;
- timestamps, tracing spans or database ordering do not affect the decision.

If deterministic selection cannot be proven, resolution fails closed with a conflict rather than choosing randomly. OD-025 controls diversity routing.

## 13. Persistence and atomic handoff

Where resolution is persisted for a Session, one transaction or durable atomic boundary must:

1. verify exact Session and submitted selection versions;
2. revalidate critical release/recall/compatibility facts;
3. compute ResolutionResult against one coherent version tuple;
4. persist immutable result;
5. transition Session `CARD_RECOGNITION → COMBINATION_RESOLVED`;
6. append mandatory audit/outbox and idempotency outcome;
7. emit one `CardCombinationResolved`.

Failure of mandatory audit/outbox causes no committed Session transition or success event. Replay after an ambiguous timeout returns the original committed result.

## 14. Event provenance gap

`CardCombinationResolved` must eventually carry or reference:

- event/schema version and event ID;
- resolution ID/version;
- Session/selection submission/version;
- combination signature/normalization/grammar versions;
- resolution type and relation/truth reference;
- safety and age/mode route decision versions;
- release/projection/rule/content manifest versions;
- episode/fallback reference;
- idempotency, correlation and audit context.

This Phase does not modify Event Catalogue or JSON Schema.

## 15. Error and fallback behavior

| Outcome | Result behavior | Play behavior |
|---|---|---|
| No released relation | `UNRESOLVED`; approved caregiver fallback | No AI generation; choose cards/stop |
| Safety match | `SAFETY_BLOCKED`; safe action | No client override or episode |
| Release/rule mismatch | No semantic success; version mismatch | Refresh/verified fallback/stop |
| Deterministic tie/conflict | No arbitrary result | Retry only after compatible data/policy |
| Valid relation, no episode | Preserve semantic result plus separate availability reason | Approved caregiver fallback; policy pending |
| Entitlement unavailable | Preserve semantic truth; separate access decision | Adult-safe route; no child paywall |
| Audit/outbox failure | Roll back persisted resolution | Session remains before resolved state |

## 16. API gaps

Baseline `POST /v1/card-combinations/resolve` is partial. Programme gaps:

- `GET /v1/linker/resolutions/{id}`
- `POST /v1/linker/resolutions/{id}/select-mode`
- `GET /v1/linker/rules/version`

The current POST accepts physical IDs directly and omits submitted selection identity, learning/reality mode, rule/projection versions and complete provenance. Safety is both a 200 enum outcome in the response shape and a 403 error in the Error Catalogue. These conflicts require a separate versioned contract review.

## 17. Owner Decisions

- `OD-023`: role/order grammar.
- `OD-024`: maximum by age.
- `OD-025`: deterministic diversity seed.
- `ODG-LINK-001`: RealityMode and imaginary confirmation.
- `ODG-LINK-002`: extended semantic types.
- `ODG-LINK-003`: entitlement sequencing.
- `ODG-LINK-004`: resolution/audit retention.
- `ODG-LINK-005`: valid relation without episode.
- `ODG-LINK-006`: offline version compatibility.

## 18. Acceptance anchors

`linker_factual.feature`, `linker_contextual.feature`, `linker_imaginary.feature`, `linker_unresolved.feature`, `linker_safety.feature`, `linker_versioning.feature`, `operator_linker.feature` and `multi_topic_regression.feature`.

## 19. Non-goals

No runtime code, OpenAPI, JSON Schema, event schema, database design, migration, RLS, AI generation, content approval, release publication, entitlement grant, Player or `SCREEN_HANDOFF` implementation.
