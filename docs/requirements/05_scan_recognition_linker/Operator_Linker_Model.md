# Operator Linker Model — Phase 5

- Status: `DRAFT_FOR_OWNER_REVIEW`
- Phase: `PHASE_5_OPERATOR_LINKER`
- Canonical Use Case: `UC-LINK-001`
- Proposed child Use Case: `UC-LINK-001.06`
- Primary screen: `O-008`
- Adjacent screen: `O-003` unified work queue
- Primary modules: `MOD-KNOW; MOD-LINKER`
- Boundaries: `MOD-RELEASE; MOD-SAFETY; MOD-AUDIT`
- Contract/schema changes: `NOT AUTHORIZED`
- Last updated: `2026-07-24`

## 1. Purpose

Đặc tả Operator Linker cho việc soạn relation draft, chạy golden set xác định, điều tra các tổ hợp `UNRESOLVED`, so sánh rule/release và đánh giá ảnh hưởng recall. Phase 5 không cấp quyền approve/publish/recall cho Relation Editor, không thay đổi runtime truth và không sửa OpenAPI, JSON Schema, migration, RLS hoặc production code.

## 2. Canonical boundary

```text
Runtime UNRESOLVED observation / authorized authoring request
                         ↓
              Operator queue projection
                         ↓
          Relation draft and evidence editing
                         ↓
       Deterministic validation and golden run
                         ↓
      Rule/release comparison + recall impact
                         ↓
              Governed human review
                         ↓
       Separate Release approval/publication
                         ↓
      Immutable published RelationProjection
```

Validation is not approval. A queue item is not truth. A draft is not runtime eligible. Recall-impact analysis is not a recall command.

## 3. Module boundary

| Responsibility | Owner | Phase 5 treatment |
|---|---|---|
| Relation draft/editor | `MOD-KNOW` | Create new immutable draft versions and validation evidence |
| Runtime resolution | `MOD-LINKER` | Read-only source of `UNRESOLVED` observations and released behavior |
| Generic assignment/SLA queue | `O-003` / workforce workflow | Own assignment, claim, due-date and review work-item policy |
| Linker-specific investigation | `O-008` | Show minimized unresolved evidence and link it to a draft |
| Golden execution | Validation service boundary | Deterministic evaluation against exact input/rule/projection/release/test versions |
| Release comparison/publication | `MOD-RELEASE` | Read-only comparison in O-008; approval/publish outside O-008 |
| Recall authority | `MOD-SAFETY` / incident workflow | O-008 may assess impact only; O-027 or governed safety workflow acts |
| Audit | `MOD-AUDIT` | Append-only command, validation, comparison and privileged-read evidence |

## 4. Concept catalogue

| Concept | Identity | Source of truth | Mutability | Minimum provenance | Runtime effect |
|---|---|---|---|---|---|
| `KnowledgeRelationDraftVersion` | relation ID + monotonic draft version | Knowledge authoring store | New version per committed change | Parent/released version, actor, change set, evidence refs, correlation | None before governed release |
| `LinkerGoldenSetVersion` | golden-set ID + version + digest | Governed test catalogue | Immutable once used as release evidence | Case set, expected outcomes, profile/schema versions, approver refs when approved | None directly |
| `LinkerGoldenCase` | case ID + golden-set version | Golden catalogue | New set version for change | Synthetic/released fixture refs, expected semantic/safety/availability outcome | Test-only |
| `LinkerGoldenRun` | run ID | Validation evidence | Append-only | Draft/projection/rule/release/golden versions, input/output fingerprints, failures | May block review eligibility; never approves |
| `UnresolvedQueueItem` | opaque queue-item ID + version | Authorized operational projection | Status/assignment through workflow | Minimized combination signature, observed release/rule versions, aggregate counts, audit refs | None; cannot create relation automatically |
| `RuleReleaseComparison` | comparison ID/fingerprint | Derived read model | Immutable for exact tuple | Left/right rule, projection, release, schema, recall versions and field diff | Read-only |
| `RecallImpactAssessment` | assessment ID + source recall version | Derived safety/release analysis | Append-only assessment | Exact recall scope/version, affected released/draft relations, golden cases, packs/content refs, unknowns | No recall/publish action |

## 5. Relation editor requirements

1. Released relation/projection fields are read-only.
2. Any change to a released version creates a new draft lineage.
3. Draft writes require exact expected version, idempotency key, correlation ID and current authorization.
4. Truth/evidence, safety and age/mode groups remain separate.
5. Vector or AI output is labelled as a proposal in operator metadata and cannot populate released truth without human-governed review.
6. Validation runs truth and safety gates before age/mode routing.
7. A successful validation or golden run only changes validation evidence/eligibility; it does not approve or publish.
8. Source/evidence or parent-version change invalidates dependent review evidence.

## 6. Draft lifecycle

The source catalogue preserves `DRAFT`, `VALID` and `INVALID` for O-008. Phase 5 interprets them without inventing a release transition:

```text
DRAFT
  ├─ validate failed ─> INVALID
  └─ validate passed ─> VALID

VALID
  ├─ source/draft changed ─> DRAFT with dependent reviews invalidated
  └─ submit governed review ─> external review workflow

RELEASED
  └─ propose change ─> new DRAFT lineage
```

`VALID` means validation completed for an exact draft version. It does not mean approved, released or active.

## 7. Golden-set governance

A golden run is deterministic only when it pins:

- golden-set ID/version/digest;
- every case ID and fixture/source classification;
- exact draft or RelationProjection version;
- LinkerRuleSet, normalization and grammar versions;
- truth/safety/age-mode/language profile versions;
- release and pack context when tested;
- expected semantic, safety, content-availability and recall outcomes;
- runner/schema/tool version;
- input and output fingerprints.

The same complete tuple must produce the same case outcomes and ordered failure report.

## 8. Current golden-set conflict

`tests/golden/linker_golden_set.csv` is a source fixture, not an approved production governance contract:

- it contains only three examples from one animal topic;
- it uses `FACT`, while canonical RealityMode remains unresolved under `ODG-LINK-001`;
- it does not carry truth/safety/routing/release/projection/rule/recall versions;
- it conflates expected prompt/content with semantic outcome;
- it has no approval, lifecycle, digest or provenance fields.

Phase 5 does not edit this file because the BA task may only add acceptance tests under `tests/acceptance/**`. Production use of this set remains blocked by `ODG-OPS-LINK-001`.

## 9. Golden execution outcomes

| Condition | Outcome |
|---|---|
| All cases match exact expected axes | `PASSED` evidence for that exact tuple only |
| Expected/actual mismatch | `FAILED`; field/case diff recorded |
| Multiple equally eligible candidates | `CONFLICT`; no arbitrary candidate |
| Test/rule/projection version mismatch | `VERSION_MISMATCH`; run invalid |
| Missing required safety/provenance | `BLOCKED`; no review eligibility |
| Runner/service failure | `TECHNICAL_FAILURE`; prior evidence unchanged |

No outcome grants approval or publication.

## 10. Unresolved queue

The unresolved queue is an investigation projection, not a runtime fallback generator. Priority and SLA behavior remain unapproved.

Minimum safe queue item:

- opaque item/version;
- deterministic combination signature or minimized topic/concept projection;
- observed semantic outcome `UNRESOLVED`;
- exact release/projection/rule/normalization versions;
- aggregate observation count and bounded time bucket;
- current assignment/work-item reference if authorized;
- linked relation draft or released resolution reference when present;
- stale/superseded marker;
- privacy classification and audit correlation.

It must not expose raw child identity, Household, camera frame, activation code, license token, unrestricted Session data or unrestricted prompts.

## 11. Queue intake and deduplication

No canonical unresolved-intake event or deduplication policy exists. Until Owner approval:

- do not create a durable queue item directly from every child runtime event;
- do not rank by child identity or sensitive profile;
- do not infer popularity, urgency, SLA or business priority;
- do not auto-create or auto-publish a relation;
- treat queue-state/dedupe/threshold behavior as a versioned contract gap.

`O-003` owns generic assignment and SLA behavior. `O-008` consumes only an authorized Linker-specific projection.

## 12. Queue triage

Allowed Phase 5 logical actions:

- open minimized unresolved evidence;
- compare against current released relation/rules;
- link to an existing draft or create a new draft if authorized;
- run deterministic validation/golden cases;
- mark an item as resolved only through observation of a compatible published release, not by an editor toggle.

Dismiss/ignore, priority, SLA, automatic closure and bulk actions require `ODG-OPS-LINK-002`.

## 13. Rule/release comparison

Comparison is read-only and must pin both sides:

- release ID/version and lifecycle;
- relation projection and Linker rule versions;
- normalization/grammar, truth/safety/routing/language profiles;
- source relation versions and approval provenance;
- golden-set/run evidence;
- recall/suspension/minimum-safe overlays;
- manifest/pack binding where applicable.

The diff separates added, removed, changed and unknown fields. Missing evidence is shown as incomplete, never as equal.

## 14. Comparison constraints

- Draft-to-released comparison does not make draft values authoritative.
- Released-to-released comparison does not select rollback or active release.
- A comparison cannot override recall, safety, compatibility or release gates.
- Restricted safety/evidence detail is permission-filtered server-side.
- Comparison output is reproducible from its exact tuple and retained according to approved audit policy.

## 15. Recall impact

Recall impact assessment answers which exact artifacts and tests may be affected by a trusted recall version:

- relation versions and projection entries;
- Linker rules, safety/routing profiles and golden cases;
- releases, offline pack generations and content/fallback references;
- unresolved queue items that may become stale;
- known affected versus unknown/unverified dependencies.

It preserves exact-scope behavior: unaffected resources remain independently evaluable.

## 16. Recall authority boundary

O-008 may:

- read an authorized recall-impact projection;
- compare before/after rule/release behavior;
- create a corrected relation draft;
- submit evidence to the governed safety/release workflow.

O-008 may not:

- issue, broaden, narrow, clear or supersede recall;
- choose active-session severity;
- activate rollback or publish replacement;
- mark runtime safe by editing a draft;
- reveal restricted incident detail to unauthorized roles.

Actual recall action remains with `MOD-SAFETY`/O-027 and governed release/incident workflows.

## 17. Authorization

| Actor | Allowed | Denied |
|---|---|---|
| `R-RESEARCH` | Create/edit assigned evidence/relation draft | Approve safety/release; publish; recall |
| `R-PRODUCT` | Create content within scope; view comparisons/queue as granted | Self-approve/publish unless a separate approved role permits it |
| `R-DEVREV` | Assigned age/mode validation/review | Edit unrelated safety/evidence; publish |
| `R-SAFETY` | Assigned safety review and recall-impact read | Unscoped content edit; single-party publish |
| `R-RELEASE` | Read release comparison; act only in separate release workflow | Edit relation truth as release shortcut |
| `R-AGENT` | Propose candidates and run bounded evaluation | Approve, publish, recall, clear recall, grant rights |
| Auditor/security reader | Purpose-bound read/audit | Draft mutation unless separately authorized |

The current programme Permission Matrix lacks relation/golden/queue/impact-specific columns; the Phase 5 delta remains a proposal for backend authorization design.

## 18. Command and transaction rules

- Every save, validate, golden-run request, queue claim/link and review submission uses idempotency and correlation.
- Expected draft/queue/release/recall versions are mandatory for mutations.
- Draft commit plus mandatory audit/outbox is atomic.
- Validation/golden work is retryable; a repeated exact request returns the prior run or a stable duplicate outcome.
- Comparison and impact reads are side-effect free except purpose-bound privileged-read audit.
- Audit failure blocks security/release-critical mutation.

## 19. Events and audit

Proposed outcomes:

- `RelationDraftSaved`;
- `RelationValidationCompleted`;
- `LinkerGoldenRunCompleted`;
- `UnresolvedQueueItemLinked`;
- `RuleReleaseCompared` as audit/telemetry, not a domain state change;
- `RecallImpactAssessed` as audit evidence, not recall issuance.

The absence of a canonical unresolved-intake event is an accepted gap. Phase 5 does not modify `contracts/Event_Catalogue.csv` or event schemas.

## 20. Error model

| Error | Safe behavior |
|---|---|
| `RELATION_DRAFT_VERSION_CONFLICT` | Reload exact current draft; no partial overwrite |
| `GOLDEN_SET_VERSION_MISMATCH` | Reject run; pin compatible set/rules |
| `GOLDEN_SET_VALIDATION_FAILED` | Show case/axis failures; no review eligibility |
| `UNRESOLVED_QUEUE_DATA_UNAVAILABLE` | Keep drafts unchanged; retry or leave |
| `UNRESOLVED_QUEUE_ITEM_STALE` | Refresh item and released comparison |
| `RULE_RELEASE_COMPARE_INCOMPLETE` | Show unknown/incomplete fields; do not claim equality |
| `RECALL_IMPACT_INCOMPLETE` | Block safety/release conclusion; escalate to governed workflow |
| `REVIEW_SELF_APPROVAL_DENIED` | Assign independent reviewer |
| `AGENT_APPROVAL_FORBIDDEN` | Deny, audit and alert according to security policy |

## 21. Screen boundary

- `O-008`: Linker-specific relation editor, golden runner, minimized unresolved detail, rule/release diff and recall-impact read.
- `O-003`: generic work queue assignment, priority and SLA shell.
- `O-025`: release canary/publish.
- `O-027`: incident and recall authority.
- `O-033`: audit/provenance exploration.

No new canonical Screen ID is invented.

## 22. Source conflicts and gaps

1. O-008 catalogue has only `DRAFT;VALID;INVALID`; it does not define queue, golden-run, comparison or recall-impact states.
2. `tests/golden/linker_golden_set.csv` lacks multi-topic/version/safety/recall/provenance governance and uses unresolved `FACT`.
3. No canonical unresolved intake/deduplication/retention contract exists.
4. Permission Matrix has no relation/golden/queue/impact-specific permissions.
5. No internal authoring/validation/golden/queue/compare/impact API contract exists.
6. Event Catalogue has no canonical Linker golden-run or unresolved-queue event.
7. Final independent relation/release approver remains affected by `OD-061`.

## 23. Owner Decisions

- `OD-023`, `OD-024`, `OD-025`.
- `OD-061`: independent release approver.
- `ODG-LINK-001`, `ODG-LINK-002`, `ODG-LINK-004`, `ODG-LINK-005`.
- `ODG-OPS-LINK-001`: golden-set governance and approval lifecycle.
- `ODG-OPS-LINK-002`: unresolved intake/dedupe/priority/SLA/closure policy.
- `ODG-OPS-LINK-003`: relation-specific author/reviewer/approver permission and separation.
- `ODG-OPS-LINK-004`: recall-impact completeness threshold and restricted-detail projection.

## 24. Acceptance anchors

- `operator_relation_editor.feature`
- `operator_golden_set.feature`
- `operator_unresolved_queue.feature`
- `operator_rule_release_compare.feature`
- `operator_recall_impact.feature`

## 25. Non-goals

No relation/release/recall approval, production content creation, OpenAPI/JSON Schema/Event Catalogue change, migration/RLS, runtime code, AI/provider call, package installation, prototype, screenshot, manifest or visual approval is produced by Phase 5.
