# Resolution Type Proposal — Phase 3

- Status: `PROPOSAL_ONLY`
- Owner approval: `REQUIRED`
- Production enum change: `NOT AUTHORIZED`
- Backward-compatibility review: `REQUIRED BEFORE CONTRACT CHANGE`
- Last updated: `2026-07-24`

## 1. Baseline

The only current production-baseline resolution types are:

| Type | Meaning | Episode may be null | Current sources |
|---|---|---|---|
| `FACTUAL` | Explicit released factual relation | Yes | BR-LINK-002; OpenAPI; event schema |
| `CONTEXTUAL` | Released relation valid under stated context/qualifier | Yes | BR-LINK-002; OpenAPI; event schema |
| `IMAGINARY` | Released imaginative relation explicitly distinct from factual reality | Yes | BR-LINK-002/005; OpenAPI; event schema |
| `UNRESOLVED` | No compatible released result | Yes | BR-LINK-002/007; OpenAPI; event schema |
| `SAFETY_BLOCKED` | Released safety rules prohibit continuation | Must be null | BR-LINK-002/006; OpenAPI; event schema |

No proposal below changes this enum.

## 2. Semantic proposals

| Proposed label | Possible meaning | Preferred modelling question | API impact if separate type | UI impact | Test impact | Compatibility/Owner Decision |
|---|---|---|---|---|---|---|
| `CONDITIONAL` | Relation true only when an explicit condition holds | Separate resolution type or `relation_kind` under `CONTEXTUAL`? | Enum expansion; older clients need unknown-enum handling | Must state condition, never universal fact | Condition-preservation and downgrade tests | `[OWNER DECISION REQUIRED] ODG-LINK-002` |
| `PROCESS` | Ordered transformation/development relation | Resolution type or content/relationship form? | Enum expansion or additive field | May show process wording without autoplay | Multi-step order and provenance tests | `[OWNER DECISION REQUIRED] ODG-LINK-002` |
| `SEQUENCE` | Ordered routine/story/action steps | Resolution type or relation kind routed by mode? | Enum expansion or additive field | Must not imply child score/wrong answer | Sequence-order and accessibility tests | `[OWNER DECISION REQUIRED] ODG-LINK-002` |

Until approved, these labels may appear only as proposed test metadata or relation-kind candidates. They must not appear in production `resolution_type`.

## 3. Operational/access proposals

| Proposed label | Why it is not automatically a resolution type | Proposed separate axis | API impact | UI impact | Test impact | Owner Decision |
|---|---|---|---|---|---|---|
| `ENTITLEMENT_REQUIRED` | Access status does not change semantic truth | `access_decision` / block reason | Additive decision reference or versioned response | Adult-safe route; no child paywall | Rights unchanged; no client grant | `ODG-LINK-003` |
| `CONTENT_NOT_AVAILABLE` | A factual relation may exist without an episode | `content_availability` | Additive availability reason | Approved caregiver fallback | Semantic result preserved | `ODG-LINK-005` |
| `AGE_MODE_BLOCKED` | Missing eligible route does not make relation false | `routing_decision` | Additive route status | Ask adult to change mode/cards; no blame | Truth-before-age tests | `ODG-LINK-001/002` |
| `EDITION_RECALLED` | Physical safety lifecycle outcome precedes/blocks use | `edition_safety_decision` | Existing error/status mapping | Safety guidance | Recall precedence | Existing BR-ENT-008; contract review |
| `OFFLINE_DATA_MISSING` | Local artifact availability failure | `offline_availability` | Additive operational reason | Reconnect or safe local fallback | Verified-pack negative tests | `ODG-LINK-006` |

## 4. Source conflicts

1. `SAFETY_BLOCKED` is a 200 response enum in the OpenAPI response shape and event schema, while `LINKER_SAFETY_BLOCKED` is HTTP 403 in the Error Catalogue.
2. OpenAPI permits nullable `episode_id` but does not distinguish no-content, no-access or unresolved reasons.
3. `CardCombinationResolved` requires `episode_id` even though it may be null and lacks provenance/version/audit fields.
4. F-030 catalogue uses `VALID`, `IMAGINARY`, `UNSUPPORTED`, `SAFETY_BLOCKED`; `VALID`/`UNSUPPORTED` do not map one-to-one to the baseline resolution enum.
5. Existing state catalogue adds `VERSION_MISMATCH`, which is operational rather than semantic.

A future contract task must select a compatible representation and define unknown-enum handling. This documentation task does not resolve these conflicts.

## 5. Backward-compatibility requirements

If an Owner later approves enum expansion:

- publish a versioned OpenAPI/event schema change;
- document old-client handling of unknown types;
- keep `SAFETY_BLOCKED` non-overridable;
- migrate stored/read models without rewriting historical results;
- preserve exact original release/rule/projection provenance;
- add contract, integration, golden and negative safety tests;
- update F-030/O-008 mappings and user-facing language;
- do not infer new historical types from old free text.

If modelling uses additive axes instead:

- define required/optional fields and combinations;
- prevent contradictory states such as `SAFETY_BLOCKED` with playable episode;
- keep baseline enum semantics unchanged;
- version Event Catalogue and payload schema.

## 6. Recommendation status

No option is approved or selected here. The modelling questions and impact analysis are ready for Product, Knowledge, Safety, Session, Entitlement and API owner review.
