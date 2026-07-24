# Relation Projection Model — Phase 3 and Phase 5 Operator Extension

- Status: `DRAFT_FOR_OWNER_REVIEW`
- Phase: `PHASE_3_LINKER_CORE; PHASE_5_OPERATOR_LINKER`
- Primary owner: `MOD-KNOW`
- Runtime consumer: `MOD-LINKER`
- Release owner: `MOD-RELEASE`
- Contract/schema changes: `NOT AUTHORIZED`
- Last updated: `2026-07-24`

## 1. Purpose

Đặc tả projection bất biến mà Linker được phép dùng để phân giải một submitted CardSelectionSet. Tài liệu không chốt database schema, không tạo relation, không sửa release manifest và không cho runtime đọc draft graph.

## 2. Boundary

```text
Knowledge authoring/review
        ↓
Approved relation versions
        ↓
Release build and validation
        ↓
Immutable RelationProjection
        ↓
Verified active release / verified offline pack
        ↓
Linker read-only lookup
```

`RelationProjection` không phải authoring graph, vector index, episode player, entitlement ledger hoặc CardSelectionSet.

## 3. Concept catalogue

| Concept | Owner | Stable identity | Source of truth | Lifecycle | Mutability | Privacy class | Offline | Version/provenance | Audit |
|---|---|---|---|---|---|---|---|---|---|
| `KnowledgeRelationVersion` | `MOD-KNOW` | Opaque relation/version ID | Approved knowledge relation | DRAFT;REVIEW;APPROVED;RELEASED;RETIRED | Released version immutable | INTERNAL_RELEASE_METADATA | Only through verified pack | Relation version; approval references; evidence references | Author/review/approval transitions |
| `RelationProjection` | `MOD-RELEASE` build; `MOD-LINKER` read | Projection ID + version | Immutable published release artifact | BUILT;VALIDATED;PUBLISHED;SUPERSEDED;SUSPENDED | New projection for every released change | INTERNAL_RELEASE_METADATA | Yes, only verified compatible pack | Release; rule set; source relation versions; checksum/signature reference | Build/validate/publish/rollback |
| `CombinationSignature` | `MOD-LINKER` | Deterministic digest/serialization profile | Exact submitted selection + approved grammar | REQUEST_SCOPED | Immutable per resolution attempt | FAMILY_RUNTIME_DERIVED | Yes when profile is in verified pack | Normalization profile; grammar; ordered concept/slot refs | Persist only with resolution provenance |
| `LinkerRuleSet` | `MOD-KNOW`/Product policy | Rule-set ID + version | Approved released rules | DRAFT;APPROVED;RELEASED;RETIRED | Released version immutable | INTERNAL_RELEASE_METADATA | Only verified released version | Truth; safety; age/mode; tie-break policy references | Approval/release/use version |
| `RelationProjectionCompatibility` | `MOD-RELEASE` | Evaluation tuple | Published compatibility metadata | COMPATIBLE;INCOMPATIBLE;UNKNOWN;STALE | Evaluation is immutable for exact tuple | INTERNAL_RELEASE_METADATA | Yes when signed in pack | Projection; rule; release; normalization; schema versions | Mismatch/block outcome |

Exact retention periods remain subject to Privacy/Legal approval. Runtime must not retain derived family context indefinitely.

## 4. Minimum projection content

A future versioned contract must represent at least:

- projection ID, semantic version/build identity and immutable release ID;
- source relation IDs/versions and approval provenance;
- normalization and grammar profile versions;
- canonical combination signatures or deterministic lookup keys;
- relation kind/predicate and approved role/slot interpretation;
- truth-scope classification/evidence references;
- safety rule references and precedence metadata;
- age/mode/language route references;
- approved episode/content/fallback references when present;
- schema version, build checksum and verification provenance;
- compatibility bounds for runtime, rule set and offline pack;
- published, superseded, suspended or rollback state.

The projection must not contain activation secrets, claimant identity, raw child data, camera frames or unrestricted operator notes.

## 5. Runtime eligibility

Linker may read a projection only when all are true:

1. Projection belongs to the exact active release, or to the exact verified offline pack selected by Offline Content.
2. Projection and referenced rule set are published, not draft.
3. Integrity and compatibility checks pass for the exact normalization/grammar/runtime versions.
4. No applicable suspension, rollback or safety invalidation supersedes it.
5. Required provenance is complete enough to reproduce the decision.

`UNKNOWN`, `STALE`, missing provenance or incompatible versions must not be treated as eligible.

## 6. Normalization input

The projection is queried with an immutable submitted selection snapshot, not a mutable client list.

Normalization must preserve:

- selection-set ID and submitted version;
- deterministic total order;
- approved role assignment and grammar version when OD-023 is resolved;
- stable concept/card/edition references and their validation versions;
- selection constraint profile version;
- age-band, learning mode, reality-mode and language inputs only when their canonical contracts exist;
- active release or verified offline pack identity.

Linker must not derive semantic roles from scan order, event arrival, UI layout, topic-specific names or vector similarity.

## 7. Lookup and candidate rules

1. Build `CombinationSignature` using a released normalization profile.
2. Load the exact compatible projection/rule versions.
3. Evaluate applicable safety constraints before age routing.
4. Match an explicit released relation entry.
5. Use only published deterministic precedence/tie-break metadata.
6. If zero explicit entries match, return the baseline `UNRESOLVED` outcome.
7. If multiple entries remain equally eligible and no released deterministic rule selects one, return a resolution conflict; do not choose by database order, clock, random value or client preference.
8. Vector similarity may produce an operator candidate outside runtime, but cannot create or choose runtime truth.

`OD-025` blocks any diversity routing that would require a deterministic seed.

## 8. Compatibility tuple

The minimum deterministic compatibility tuple is:

```text
relation_projection_version
+ linker_rule_set_version
+ release_id
+ normalization_profile_version
+ grammar_profile_version when applicable
+ safety_policy_version
+ age_mode_profile_version
+ language_profile_version
+ offline_pack_version when applicable
```

Missing or mismatched required members yield `LINKER_RELEASE_MISMATCH` or `LINKER_RULES_NOT_AVAILABLE` according to the future contract. Client code cannot suppress a mismatch.

## 9. Release and rollback

- Published projection bytes and semantic mapping are immutable.
- A change to relation, truth scope, safety, age/mode route or deterministic precedence creates a new version.
- Approve and publish remain separate human-authorized gates.
- AI Agent may propose/evaluate candidates but cannot approve or publish.
- Rollback selects another already validated immutable projection and retains provenance of the superseded one.
- Runtime result records the projection actually used, not only the currently active projection after the fact.

## 10. Operator boundary

`O-008` may support draft editing, validation and golden-set evaluation. It does not make draft data runtime-eligible and does not bypass independent science/development/safety/release gates.

Vector or AI suggestions on `O-008` must be visibly marked as proposals for authorized reviewers and never presented as released truth. No operator screen may mutate a released relation in place.

Phase 5 extends this boundary:

- validation and golden pass are exact versioned evidence, not approval;
- unresolved observations are minimized work projections, not relation truth;
- queue linking cannot mark a semantic resolution;
- rule/release comparison is read-only and preserves unknown fields;
- recall-impact assessment cannot issue, clear or alter recall;
- O-003 owns queue workflow, O-008 Linker investigation/editor, O-025 release action and O-027 recall action.

Detailed model: `Operator_Linker_Model.md`.

## 11. Offline boundary

Offline Linker uses a projection only through a verified pack supplied by Offline Content. Phase 3 defines compatibility inputs but does not define signing, license, recall-freshness or pack activation implementation. Those remain Phase 4.

Absence of a compatible verified local projection must not trigger online AI, create a relation or ignore a release mismatch.

## 12. Failure behavior

| Condition | Outcome |
|---|---|
| No explicit released relation | `UNRESOLVED`; approved caregiver fallback only |
| Projection missing | `LINKER_RULES_NOT_AVAILABLE`; no resolution event |
| Projection/runtime version mismatch | Baseline `VERSION_MISMATCH` screen state / `LINKER_RELEASE_MISMATCH` |
| Multiple unresolved eligible candidates | `LINKER_RESOLUTION_CONFLICT`; no arbitrary choice |
| Safety rule applies | `SAFETY_BLOCKED`; client override denied |
| Provenance incomplete | Fail closed; no `CardCombinationResolved` success event |
| Draft relation supplied | Reject as ineligible and audit bypass attempt where appropriate |

## 13. Owner Decisions and blockers

- `[OWNER DECISION REQUIRED] OD-023`: role/order grammar.
- `[OWNER DECISION REQUIRED] OD-024`: maximum combination length by age.
- `[OWNER DECISION REQUIRED] OD-025`: deterministic diversity seed/routing.
- `[OWNER DECISION REQUIRED] ODG-LINK-002`: whether conditional/process/sequence are separate resolution types or relation kinds.
- `[OWNER DECISION REQUIRED] ODG-LINK-006`: offline rule-version compatibility and freshness policy.

## 14. Acceptance anchors

- `linker_versioning.feature`
- `linker_factual.feature`
- `linker_safety.feature`
- `operator_linker.feature`
- `operator_relation_editor.feature`
- `operator_golden_set.feature`
- `operator_unresolved_queue.feature`
- `operator_rule_release_compare.feature`
- `operator_recall_impact.feature`
- `multi_topic_regression.feature`

## 15. Non-goals

No production graph build, vector database, OpenAPI/schema change, database schema, migration, RLS, runtime code, AI call, release approval or published content is created by this document.
