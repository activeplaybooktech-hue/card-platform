# UC-LINK-001.06 — Govern Operator Linker data and evidence

## 1. Metadata

- Status: `PROPOSED_DERIVATION_FOR_OWNER_REVIEW`
- Phase: `PHASE_5_OPERATOR_LINKER`
- Parent Use Case: `UC-LINK-001`
- Requirement owner: Product Owner / Knowledge Owner
- Last updated: `2026-07-24`

## 2. Capability, Feature and Use Case ID

`CAP-09;CAP-15;CAP-16`; `LINK-001;OPS-004`; `UC-LINK-001.06`.

## 3. Module owner

`MOD-KNOW` owns relation drafts; `MOD-LINKER` supplies minimized unresolved observations; `MOD-RELEASE` owns published projections; `MOD-SAFETY` owns recall authority; `MOD-AUDIT` owns immutable evidence.

## 4. Actors

Authorized Product/Evidence editor, Development Reviewer, Safety Reviewer, Release Manager read boundary, auditor/security reader and validation service. AI Agent is proposal/evaluation-only.

## 5. Goal

Create and validate a versioned relation draft, investigate unresolved combinations, compare exact rule/release behavior and assess recall impact without bypassing human review, release or recall authority.

## 6. Trigger

An authorized operator opens O-008 from a relation, validation failure, minimized unresolved work item, release comparison or recall-impact reference.

## 7. Preconditions

- Workforce authentication and current resource assignment.
- Exact draft/released/queue/release/recall versions are available.
- Required permission is enforced server-side.
- Validation/golden source is versioned and integrity-checkable.
- Restricted evidence is filtered for the actor.

## 8. Success postconditions

- Draft/validation/golden evidence is committed with exact provenance.
- Queue item may be linked to a draft, but closes only through an observed compatible published release.
- Comparison/impact results are reproducible and read-only.
- Released runtime data and recall state remain unchanged.

## 9. Minimum guarantee on failure

No partial draft overwrite, no invalid review eligibility, no queue-driven auto relation, no release/recall mutation and no restricted child/incident data exposure.

## 10. Scope and out of scope

In scope: relation draft, validation, golden set, unresolved investigation, rule/release comparison, recall impact and governed review submission. Out of scope: final approval/publish/recall, runtime generation, pack build, production data repair and visual implementation.

## 11. Main flow

1. Authorize actor and exact resource versions.
2. Load draft or create a new draft lineage from an immutable released version.
3. Load minimized unresolved/comparison/recall evidence when requested.
4. Edit relation, truth/evidence, safety and age/mode fields within permission.
5. Commit a version-guarded draft.
6. Validate structure, truth/safety precedence and provenance.
7. Run a deterministic pinned golden set.
8. Compare draft/rules with the selected released tuple.
9. Review exact recall impact and unknown dependencies.
10. Link unresolved item to draft if applicable.
11. Submit the exact eligible draft to the external governed review workflow.
12. Record audit/outbox and leave the active release unchanged.

## 12. Alternative flows

- Read-only released comparison without editing.
- Golden run against two released tuples for regression analysis.
- Open a stale unresolved item and refresh to the current release.
- Recall impact identifies no affected resources.
- Create a corrected draft from a recalled/suspended relation while runtime remains blocked.

## 13. Exception flows

- Stale draft/queue/release version.
- Golden set or runner version mismatch.
- Missing safety/provenance evidence.
- Comparison or recall-impact dependency incomplete.
- Self-approval/Agent approval attempt.
- Unresolved queue unavailable or restricted.
- Audit/outbox failure.

## 14. Business Rules

`BR-LINK-001;BR-LINK-003;BR-LINK-004;BR-LINK-006;BR-LINK-008;BR-LINK-010;BR-LINK-011;BR-LINK-012;BR-LINK-020..028;BR-REL-001;BR-REL-002;BR-RECALL-001;BR-RECALL-002`.

## 15. Field validation

Opaque IDs, expected versions, complete relation operands, explicit truth/safety fields, evidence references, allowed routing values, golden-set digest, exact comparison tuple, recall scope/version and bounded operator reason. Client approval/publish/recall flags are rejected.

## 16. Authorization and recent auth

Backend enforces exact edit, validate, queue, comparison, safety-detail and review permissions. Sensitive release/recall actions remain in separate workflows with approved recent-auth/dual control. Agent and author self-approval are denied.

## 17. Device requirements

Operator desktop browser at `1440×1024` or `1280×800`; keyboard access required. Offline writes are unsupported. Tablet is read-only review only if separately approved.

## 18. Privacy

Unresolved projection excludes child/Household identity, camera frame, activation code, license token and unrestricted Session data. Privileged evidence reads are purpose-bound and audited.

## 19. Audit

Actor/service, assignment, command, resource/version, before/after draft refs, validation/golden/comparison/impact tuple, outcome, denial, idempotency and correlation. Restricted evidence body is not copied into general analytics.

## 20. UI screens and states

Primary `O-008`; adjacent `O-003`, `O-025`, `O-027`, `O-033`. Preserve 15 required screen states. Phase 5 adds domain projections `GOLDEN_FAILED`, `UNRESOLVED_QUEUE`, `COMPARE_INCOMPLETE` and `RECALL_IMPACT_BLOCKED` without claiming new canonical Screen Catalogue states.

## 21. Data read/write

Read released relation/projection/rules, minimized unresolved projection, golden catalogue/runs, recall impact and audit summaries. Write draft versions, validation/golden evidence, queue-to-draft link and review request only.

## 22. Transaction boundary

Draft save plus audit/outbox is atomic. Queue link plus version/audit is atomic. Validation/golden are retryable workflows with immutable run evidence. Comparison/impact reads are side-effect free except privileged-read audit.

## 23. Local atomicity

Unsaved browser edits never alter server or released state. A committed draft version is immutable; later edits create another version. No offline write queue is implied.

## 24. Idempotency

Every command requires idempotency/correlation. Same exact validation/golden input returns an existing run or stable duplicate result. Changed input, draft, rule, release, recall or golden version creates a new run.

## 25. Concurrency

Expected versions protect draft and queue link updates. Release/recall changes during analysis make comparison/impact stale and require refresh. Recall/suspension wins over draft or cached allow.

## 26. API mapping

Internal operator authoring, validation/golden, unresolved queue, comparison and recall-impact operations are gaps recorded in `API_Gap_Matrix.csv`. No route or OpenAPI operation is created by this task.

## 27. Event mapping

Proposed `RelationDraftSaved`, `RelationValidationCompleted`, `LinkerGoldenRunCompleted`, `UnresolvedQueueItemLinked`; `RuleReleaseCompared` and `RecallImpactAssessed` are audit/telemetry outcomes. No canonical unresolved-intake event currently exists.

## 28. Error and recovery

Use `RELATION_DRAFT_VERSION_CONFLICT`, `GOLDEN_SET_VERSION_MISMATCH`, `GOLDEN_SET_VALIDATION_FAILED`, `UNRESOLVED_QUEUE_DATA_UNAVAILABLE`, `UNRESOLVED_QUEUE_ITEM_STALE`, `RULE_RELEASE_COMPARE_INCOMPLETE`, `RECALL_IMPACT_INCOMPLETE`, `REVIEW_SELF_APPROVAL_DENIED` and `AGENT_APPROVAL_FORBIDDEN`.

## 29. Telemetry

Command category/outcome, version categories, case/failure counts, queue age/count buckets, comparison/impact completeness and duration. No child/Household identifier, raw relation evidence, restricted recall details or full prompt.

## 30. NFR

Deterministic golden/comparison output, immutable provenance, backend authorization, least disclosure, keyboard accessibility, large-text/reduced-motion support, retryable validation and no unapproved SLA/performance number.

## 31. Gherkin

`operator_relation_editor.feature`, `operator_golden_set.feature`, `operator_unresolved_queue.feature`, `operator_rule_release_compare.feature`, `operator_recall_impact.feature`.

## 32. Negative security

- Released relation in-place edit is denied.
- AI Agent/self-approval/publish/recall is denied and audited.
- Queue item cannot expose raw child/Household/session data.
- Client cannot mark an unresolved item resolved or override recall.
- Comparison cannot select active/rollback release.
- Missing impact evidence cannot be treated as safe.

## 33. Dependencies

Workforce IAM, `O-003` assignment workflow, Knowledge authoring, validation/golden runner, Linker provenance, Release projection, Safety recall projection, Audit/outbox and approved retention.

## 34. Owner Decisions

`OD-023;OD-024;OD-025;OD-061;ODG-LINK-001;ODG-LINK-002;ODG-LINK-004;ODG-LINK-005;ODG-OPS-LINK-001..004`.

## 35. Traceability

`UC-LINK-001.06 → BR-LINK-020..028 → O-008/O-003 boundary → Phase 5 operator acceptance features → Scan_Recognition_Linker_Traceability.csv`.

## 36. Definition of Ready

- Golden governance, unresolved intake/queue lifecycle, permission separation and recall-impact projection have assigned owners.
- Exact command/data/event gaps are reviewed.
- O-008 copy/actions affected by unresolved decisions remain blocked.
- Synthetic deterministic multi-topic fixture plan and human visual reviewer are identified before visual work.

## 37. Definition of Done

- Draft/released/validated/approved/published meanings remain distinct.
- Golden runs pin complete tuple and never approve.
- Unresolved queue is minimized and cannot auto-create truth.
- Rule/release comparison is exact and read-only.
- Recall impact cannot issue or clear recall.
- Agent/self-approval and released in-place edits are denied.
- Audit/traceability/acceptance are complete.
- No contract/runtime/database/prototype/visual change is made.
