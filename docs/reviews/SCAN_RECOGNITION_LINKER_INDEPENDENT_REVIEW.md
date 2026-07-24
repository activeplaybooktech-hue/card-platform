# Scan, Physical Card Recognition & Linker Runtime — Independent Review

## 1. Review control

- Review date: `2026-07-24`
- Review type: independent BA, mobile camera/privacy, knowledge graph, child-safety and offline runtime review
- Scope: Scan, Physical Card Recognition, Card Selection, Linker Runtime, Offline Scan/Linker boundary and Operator Linker
- Out of scope: production implementation, contract/schema changes, FRS correction, Owner Decision closure and visual approval
- Approval authority: `HUMAN/OWNER ONLY`
- Review disposition: **NOT APPROVED — BLOCKED PENDING CONTRACT, STATE-MACHINE AND OWNER REVIEW**

This report records findings only. It does not modify the FRS, approve a visual baseline, change an Owner Decision or authorize implementation.

## 2. Sources reviewed

The review used the current worktree versions of:

- `AGENTS.md` and `docs/requirements/AGENTS.md`;
- `FINAL_End_to_End_Production_Specification.docx`;
- the current programme catalogues under `operations/`, `ux/`, `contracts/`, `data/`, `security/` and `tests/`;
- `contracts/openapi/platform-api-1.0.yaml`;
- `contracts/schemas/events/CardCombinationResolved.payload.schema.json`;
- `contracts/schemas/session-plan.schema.json`;
- the complete module under `docs/requirements/05_scan_recognition_linker/`;
- `docs/traceability/Scan_Recognition_Linker_Traceability.csv`;
- the acceptance features under `tests/acceptance/scan_recognition_linker/`;
- `tests/golden/linker_golden_set.csv`;
- the signed Offline Content baseline and compatibility/boundary documents under `docs/requirements/04_offline_content_licensing/`;
- the four screen requirements under `docs/requirements/05_scan_recognition_linker/screens/`;
- the manifests and PNG evidence under `design/screens/scan-recognition-linker/`;
- `prototypes/scan-recognition-linker/`, its deterministic validator and the rendered PNG evidence;
- `docs/reviews/SCAN_RECOGNITION_LINKER_VISUAL_BATCHES_REVIEW.md`;
- `docs/reviews/SCAN_RECOGNITION_LINKER_VISUAL_BATCHES_ACCESSIBILITY.md`;
- the Active Playbook Calm Wonder design standard, screen deliverable contract, screen template, canonical tokens, supplied brand guidance and `active-playbook-screen-design` skill.

The static visual validator passed its structural checks for four manifests, 15-state inventories and 154 PNG files. This is evidence of artefact consistency only; it is not semantic, device, accessibility or human visual approval.

## 3. Baseline boundary assessment

The FRS correctly distinguishes the intended chain:

```text
Physical Card Decode
        ↓
Public Card Resolution
        ↓
Edition / Recall / Compatibility
        ↓
Card Selection Set
        ↓
Linker Resolution
        ↓
Resolution Result
        ↓
Play Session
```

The written domain baseline therefore does not equate Scan, Linker and Player, and does not equate successful public-code recognition with ownership or entitlement. `SCREEN_HANDOFF` remains a Play Session concern.

However, the current runtime contract does not preserve this boundary: `POST /v1/card-combinations/resolve` still accepts `physical_card_ids` directly. The design is separated in the FRS but not yet enforceable through the current OpenAPI/event contracts.

## 4. Findings

### BLOCKER

#### SRL-BLK-001 — Current resolve API bypasses the submitted Card Selection boundary

- Criteria: 1, 6, 8, 17, 20, 27
- Evidence:
  - `contracts/openapi/platform-api-1.0.yaml:333` defines `POST /v1/card-combinations/resolve`.
  - Its request requires `physical_card_ids` directly at lines 379–388.
  - The request has no immutable selection-set ID, submission ID, submitted version, approved order/role grammar version, Session version or complete release/rule context.
  - `docs/requirements/05_scan_recognition_linker/API_Gap_Matrix.csv` correctly records this as `API-LINK-000`, status `CURRENT_ENDPOINT_PARTIAL_CONFLICT_REVIEW`.
- Risk: a runtime implementation could skip `CardSelectionSet`, lose optimistic-concurrency guarantees, infer order from request arrival and mix semantic resolution with client-supplied input.
- Required disposition: a separately authorized, versioned contract decision must preserve the immutable submitted-selection boundary before runtime implementation. This review does not choose whether to replace or version the existing endpoint.

#### SRL-BLK-002 — `CardCombinationResolved` cannot carry required deterministic provenance and audit context

- Criteria: 14, 16, 20, 27
- Evidence:
  - `contracts/schemas/events/CardCombinationResolved.payload.schema.json:6-10` requires only `session_id`, `concept_ids`, `resolution_type` and `episode_id`.
  - It has no resolution identity/version, submitted-selection reference/version, normalized combination signature, truth/safety/routing/access decisions, release/projection/rule versions, offline pack verification tuple, recall context, idempotency/correlation or audit provenance.
  - `docs/requirements/05_scan_recognition_linker/Event_Matrix.csv` explicitly marks the existing event contract `EXISTING_EVENT_CONTRACT_INSUFFICIENT_PHASE_3_PHASE_4`.
- Risk: consumers cannot prove that the same input/release/rules produced the same result, detect mixed-version resolution, or audit an offline/safety outcome.
- Required disposition: a future contract task must define and compatibility-review the durable event. A telemetry envelope is not a substitute for required domain provenance.

#### SRL-BLK-003 — `LINKER_SAFETY_BLOCKED` has conflicting HTTP semantics

- Criteria: 11, 18, 19, 20
- Evidence:
  - OpenAPI returns `SAFETY_BLOCKED` in the HTTP `200` response enum at `contracts/openapi/platform-api-1.0.yaml:340-356`.
  - `operations/Error_Catalogue.csv` defines `LINKER_SAFETY_BLOCKED` as HTTP `403`.
  - The module error catalogue preserves the conflict as `"200 or 403 conflict"` and requires contract review.
- Risk: clients may implement different success/error branches, lose the non-overridable safe action, emit the wrong durable event, or partially transition the Session.
- Required disposition: API, Session and event owners must settle one atomic outcome contract. The client must never be able to override the safety result under either representation.

#### SRL-BLK-004 — Visual candidates encode behavior that is still Owner-controlled

- Criteria: 8, 23, 24, 28
- Evidence:
  - `prototypes/scan-recognition-linker/prototype.js:175`, `:180` and `:181` expose `Bắt đầu chơi` for F-030 success variants, including the rendered imaginary variant.
  - The F-030 `CONFIRMATION` state is simultaneously blocked pending `ODG-LINK-001`.
  - `prototypes/scan-recognition-linker/prototype.js:79` exposes `Quét thêm thẻ` on F-028, which selects a sequential multi-card scan interaction while `OD-020` remains open.
  - No Owner Decision register status was formally changed, but the visual behavior is already represented as a review candidate.
- Risk: human reviewers or implementers can read an unresolved Product choice as an approved flow. The imaginary path may bypass a confirmation policy that has not been decided.
- Required disposition: these visual candidates must not become an approved baseline until the relevant Owner Decisions are recorded or the decision-sensitive behavior is removed under an authorized visual task.

### MAJOR

#### SRL-MAJ-001 — State machines contain recovery dead ends and an implicit rollback

- Criteria: 6, 18, 19
- Evidence:
  - `State_Transitions.csv` enters `CARD_CONFIRMED`, `DUPLICATE_IGNORED`, `NOT_RECOGNIZED`, `EDITION_RECALLED` and `EDITION_RETIRED`, but declares no explicit user recovery/continue/close transition from those states.
  - `VERSION_MISMATCH` and `OFFLINE_DATA_MISSING` have no Linker close/retry/return transition and are not included in the `commit_result` source-state set.
  - `CARD_SELECTION_SET/SUBMITTING` describes rollback to `DRAFT` only in prose; there is no explicit failure, timeout or concurrency-conflict transition.
- Risk: implementations may differ on retry, manual fallback, close-wins behavior and Session state after failure; stale callbacks can race recovery.
- Required disposition: state owners must add explicit, testable exits in a future FRS/state task without turning a safety block into a bypass.

#### SRL-MAJ-002 — Online edition/recall/compatibility precedence is not explicit

- Criteria: 7, 16, 19
- Evidence:
  - The Physical Card Resolution flow checks runtime eligibility, recall/suspension and compatibility, but does not define guard priority when more than one condition applies.
  - `State_Transitions.csv` has sibling `recall_applies` and `retired_or_incompatible` branches with no precedence rule.
  - The offline model explicitly gives the highest trusted observed recall precedence, while the online scan path does not state an equivalent ordering.
- Risk: a recalled edition may be presented as merely retired/incompatible, weakening required safety and replacement guidance.
- Required disposition: Product/Safety/Physical owners must approve explicit precedence. This report does not invent the ordering, although recall safety must not be weakened by another status.

#### SRL-MAJ-003 — Visual evidence is structurally complete but not scenario-complete

- Criteria: 18, 23, 24
- Evidence:
  - F-028 has one generic `ERROR_RECOVERABLE` and one generic `ERROR_BLOCKING` render rather than distinct evidence for not recognized, duplicate ignored, camera unavailable, retired, recalled, mapping integrity failure and version mismatch.
  - The current blocking copy visually conflates stopped/retired use with recall-specific safety and replacement guidance.
  - F-030 compresses safety, missing local data, content-unavailable and version-mismatch conditions into canonical UI-state buckets without variant-level visual traceability.
  - Permission, offline, reduced-motion and large-text canonical states do have PNG evidence.
- Risk: the PNG count can appear complete while materially different recovery and safety messages remain unreviewed.
- Required disposition: future visual evidence must trace meaningful error variants, not merely canonical state names. Human visual approval remains pending.

#### SRL-MAJ-004 — Programme traceability contradicts the delivered visual artefacts

- Criteria: 24, 29
- Evidence:
  - `docs/traceability/Scan_Recognition_Linker_Traceability.csv:2-36` still records `NOT_STARTED_FUTURE_VISUAL_PHASE`.
  - Lines 37–40 add one aggregate Phase 6 row per screen and reference only a sample screenshot, not every applicable state/variant.
  - The screen requirements retain earlier `NOT_STARTED` rows alongside later Phase 6 evidence.
- Risk: there is no single reliable answer to whether a state has source, screenshot, acceptance coverage and a blocked/ready status.
- Required disposition: a future documentation task must reconcile rather than append conflicting trace rows and must preserve the full chain `Use Case → Rule → Screen → State/variant → Prototype → PNG → Acceptance → implementation task`.

#### SRL-MAJ-005 — Multi-topic golden evidence is still hard-coded to one topic family

- Criteria: 21, 22, 27
- Evidence:
  - `tests/golden/linker_golden_set.csv` contains three cases and every case starts with `PC.ANIMAL.DOG`.
  - The file has no governed golden-set version/digest, release/projection/rule tuple, safety/recall axis or provenance.
  - `multi_topic_regression.feature` is a proposed scenario outline, not a governed set of concrete multi-topic fixtures.
  - `ODG-OPS-LINK-001` correctly remains open for ownership, approval lifecycle and minimum multi-topic coverage.
- Risk: topic-specific behavior can pass all current fixtures while generic normalization, truth scope, safety and determinism fail elsewhere.
- Required disposition: Knowledge/Safety/Release/QA owners must define governed, synthetic multi-topic coverage. The current golden CSV must not be treated as a release gate.

#### SRL-MAJ-006 — Final Pack and screen catalogue still conflict on F-030 result semantics

- Criteria: 1, 12, 17, 30
- Evidence:
  - The programme Linker state catalogue uses `FACTUAL`, `CONTEXTUAL`, `IMAGINARY`, `UNRESOLVED`, `SAFETY_BLOCKED` and `VERSION_MISMATCH`.
  - `ux/Screen_Spec_Catalogue.csv` uses F-030 states `VALID`, `IMAGINARY`, `UNSUPPORTED` and `SAFETY_BLOCKED`.
  - `Existing_to_Proposed_State_Map.csv:30-31` records that `VALID` maps one-to-many and `UNSUPPORTED` conflates no semantic relation with unavailable compatible content.
- Risk: UI, API and analytics can collapse truth type, content availability and access into one state, defeating factual/imaginary clarity and entitlement separation.
- Required disposition: Owner/API/UX review is required; the module is correct not to silently normalize these source terms.

### MINOR

#### SRL-MIN-001 — F-030 plane metadata is inconsistent

- Criteria: 23, 24, 29
- Evidence:
  - `design/screens/scan-recognition-linker/F-030/screen-manifest.json:28` declares plane `PARENT`.
  - The screen catalogue and experience describe F-030 as a Family App/Play co-use result surface, while the screen uses the Wonder layer.
- Risk: the wrong review checklist may be applied to child-safety, parent gate, language and accessibility.
- Required disposition: the screen authority must clarify the canonical plane; this review does not choose it.

#### SRL-MIN-002 — Manual-selection copy implies approved positional meaning

- Criteria: 8, 23, 28
- Evidence: `prototypes/scan-recognition-linker/prototype.js:116` says `Nước đã được thêm vào đúng vị trí` while `OD-023` leaves role/order semantics open.
- Risk: the copy can imply that a semantic position has already been validated even though only deterministic total order is currently safe.
- Required disposition: Product review is required before visual approval. No canonical role or order meaning is approved by this report.

#### SRL-MIN-003 — Static accessibility evidence cannot close device interaction checks

- Criteria: 23, 24
- Evidence:
  - The accessibility review marks screen-reader semantics `PENDING_HUMAN_DEVICE`.
  - Keyboard/switch order is `PENDING_IMPLEMENTATION`.
  - Camera/OS permission behavior is `NOT_TESTED_BY_VISUAL`.
- Risk: static DOM and PNG checks can miss focus order, OS permission return paths, screen-reader announcements and large-text action reachability.
- Required disposition: retain the pending status through human/device and implementation review.

### OBSERVATION

#### SRL-OBS-001 — Core safety and privacy invariants are consistently documented

The FRS, privacy matrix and acceptance features consistently state:

- a Public Card ID identifies a card and never grants ownership or entitlement;
- activation secrets are excluded from Scan Play;
- camera frames are volatile and are not stored, uploaded, logged or placed in telemetry by default;
- manual selection is always available;
- duplicate scan is a no-op and must not create a second selection/event;
- Linker reads only released relation projections;
- vector similarity is retrieval support only and never truth;
- safety runs before age/mode routing;
- imaginary is visibly distinct from factual;
- `UNRESOLVED` does not invoke AI generation;
- the same complete input/version tuple is deterministic;
- offline resolution uses one verified active pack generation and fails closed on mismatch;
- there is no child wrong-answer state, child paywall, autoplay or Linker-owned `SCREEN_HANDOFF`.

#### SRL-OBS-002 — The error catalogue contains safe exits, but several are terminal for the same input

No reviewed catalogue row uses a generic unrecoverable message without an action. Recall, safety, provenance failure, missing offline fallback and incomplete recall impact intentionally require another card, reconnect/refresh, adult/operator handoff or stop. These are valid safe exits; they must not be relabelled as retryable bypasses. The problem is the missing explicit transition edges recorded in `SRL-MAJ-001`.

#### SRL-OBS-003 — Operator authority is appropriately constrained in the written model

Released relations are read-only; a change creates a new draft/version. Validation and golden evidence do not publish. Agent, author self-approval and direct O-008 publish/recall actions are denied. Final workforce permission splits remain open under `ODG-OPS-LINK-003`.

#### SRL-OBS-004 — Human visual approval is correctly still pending

All four manifests retain `HUMAN_ONLY`, `PENDING`, an unassigned reviewer and no approved baseline. The rendered PNGs are review candidates only.

## 5. Thirty-criterion result matrix

| # | Review criterion | Result | Finding/evidence |
|---:|---|---|---|
| 1 | Scan, Selection, Linker and Play Session separated | PARTIAL | FRS PASS; current resolve API bypasses Selection (`SRL-BLK-001`). |
| 2 | Public Card ID does not grant ownership | PASS | Consistent across FRS, privacy, entitlement rules and tests. |
| 3 | Activation secret excluded from Scan Play | PASS | Prohibited from decoder, UI, log, telemetry and Linker event fields. |
| 4 | Camera no-persistence is end-to-end | PASS_DOCUMENTED | Requirement and negative tests cover frame, crop, thumbnail, logs, crash/analytics and lifecycle disposal; production verification is out of scope. |
| 5 | Manual fallback is complete | PASS_DOCUMENTED | Available from permission denial, recognition failure, offline missing mapping and camera-unavailable paths. |
| 6 | Duplicate/concurrency handled | PARTIAL | Aggregate/debounce/race rules are strong; explicit submit-failure and terminal recovery transitions are missing (`SRL-MAJ-001`). |
| 7 | Edition/recall/compatibility precedence | PARTIAL | All checks exist; online precedence is ambiguous (`SRL-MAJ-002`). |
| 8 | Role/order not hard-coded while OD-023 open | PARTIAL | Domain preserves order without canonical roles; visual positional copy leaks meaning (`SRL-MIN-002`) and current API lacks grammar context (`SRL-BLK-001`). |
| 9 | Released relation projection only | PASS | Draft/invalid relations are excluded; released data is immutable. |
| 10 | Vector similarity does not decide truth | PASS | Explicit relation/evidence is required; ties fail closed. |
| 11 | Safety before age/mode | PASS_DOCUMENTED | Rule/evaluation order is explicit; transport semantics still conflict (`SRL-BLK-003`). |
| 12 | Imaginary distinct from factual | PASS_DOCUMENTED | Types, copy and acceptance scenarios are distinct; Final Pack state vocabulary conflict remains (`SRL-MAJ-006`). |
| 13 | `UNRESOLVED` does not call AI | PASS | No runtime generation or similarity-based guessing; approved static fallback only. |
| 14 | Deterministic by release/rules | PARTIAL | Model is deterministic; current durable event cannot prove it (`SRL-BLK-002`). |
| 15 | Offline uses verified pack only | PASS_DOCUMENTED | One active verified immutable generation; no staging/quarantine/LKG mixing. |
| 16 | Version mismatch not ignored | PASS_DOCUMENTED | Fails closed online/offline; explicit state exits and event provenance remain incomplete (`SRL-MAJ-001`, `SRL-BLK-002`). |
| 17 | Entitlement gate separate from semantic resolution | PASS_DOCUMENTED | Truth and access axes are separate; sequencing remains Owner-controlled and current API is insufficient (`SRL-BLK-001`). |
| 18 | Errors without recovery identified | PARTIAL | Catalogue entries have safe recovery/exit; state-machine edges are missing for several outcomes (`SRL-MAJ-001`, `SRL-OBS-002`). |
| 19 | No state-machine dead end/race | FAIL | Missing recovery/close/rollback transitions (`SRL-MAJ-001`); ambiguous status precedence (`SRL-MAJ-002`). |
| 20 | API/event gaps complete | PARTIAL | Required public-card, edition, selection and Linker gaps are inventoried; current resolve and event contracts remain blockers (`SRL-BLK-001`–`003`). |
| 21 | Gherkin covers factual/imaginary/safety/offline/privacy | PASS_DOCUMENTED | Dedicated feature coverage exists; governed multi-topic evidence is separate and incomplete. |
| 22 | Multi-topic fixtures not hard-coded | FAIL | Current golden set is dog-only and the multi-topic outline is not a governed fixture set (`SRL-MAJ-005`). |
| 23 | No child paywall/technical jargon | PASS_STATIC_WITH_PENDING_HUMAN | Inspected child copy has neither; no implementation/device review yet (`SRL-MIN-003`). |
| 24 | Visual error/offline/permission evidence complete | PARTIAL | Canonical states render, but error/safety variants are compressed or blocked (`SRL-MAJ-003`). |
| 25 | Operator cannot edit a released relation directly | PASS | Released relation is read-only; propose-change creates a new draft. |
| 26 | Agent cannot publish relation | PASS | Agent approval/publish/recall authority is denied. |
| 27 | Audit/provenance complete | FAIL_CONTRACT | Logical model is strong; current durable event schema is insufficient (`SRL-BLK-002`). |
| 28 | Owner Decisions self-decided by Codex | FAIL_VISUAL_GATE | No register row was formally closed, but visual candidates encode OD-020, OD-023 and ODG-LINK-001 behavior (`SRL-BLK-004`, `SRL-MIN-002`). |
| 29 | Traceability complete | FAIL | Conflicting pre-visual and Phase 6 rows; no state/variant-complete chain (`SRL-MAJ-004`). |
| 30 | No conflict with Final Pack | FAIL | F-030 `VALID/UNSUPPORTED` conflicts with canonical semantic/availability axes (`SRL-MAJ-006`). |

## 6. API and event gap assessment

The module correctly inventories the programme gaps:

- `GET /v1/public-cards/{publicId}`;
- `GET /v1/physical-editions/{editionId}/status`;
- `POST /v1/sessions/{id}/card-selections`;
- a versioned replacement or compatible revision of `POST /v1/card-combinations/resolve`;
- `GET /v1/linker/resolutions/{id}`;
- `POST /v1/linker/resolutions/{id}/select-mode`;
- `GET /v1/linker/rules/version`;
- device-local verified Offline Scan/Linker context and signed semantic-binding gaps;
- internal Operator relation, golden-set, unresolved-queue, comparison and recall-impact gaps.

The event inventory also correctly distinguishes local telemetry from durable facts. The canonical contract set is still missing:

- persisted `CardSelectionUpdated`, if the aggregate is persisted;
- atomic `CardSelectionSubmitted`;
- versioned `CardEditionBlocked` evidence where persistence/audit is required;
- a provenance-complete next version of `CardCombinationResolved`;
- durable mode/fallback events only if the corresponding Owner-controlled state is approved;
- offline context receipt/rejection contracts and Operator evidence events.

Inventory completeness does not mean contract readiness. No schema or OpenAPI change is authorized by this review.

## 7. Open Owner Decisions and decision leakage

Open decisions that directly block or constrain the reviewed module include:

- `OD-020`: single-card versus multi-card camera interaction;
- `OD-021`: public-card mapping trust/caching/signing profile;
- `OD-022`: supported public-code standard/profile;
- `OD-023`: card role grammar and order semantics;
- `OD-024`: maximum combination length by age/profile;
- `OD-025`: deterministic diversity/tie policy;
- `ODG-LINK-001` through `ODG-LINK-006`;
- `ODG-OFF-001` through `ODG-OFF-003`;
- `ODG-OPS-LINK-001` through `ODG-OPS-LINK-004`.

The documentation generally preserves these decisions as open. The identified decision leakage is limited to review candidates:

- sequential `Quét thêm thẻ` behavior while `OD-020` is open;
- `đúng vị trí` wording while `OD-023` is open;
- direct imaginary `Bắt đầu chơi` while `ODG-LINK-001` confirmation policy is open.

This report does not select an alternative and does not change any decision status.

## 8. Final independent conclusion

The module has a strong written separation of Scan, Selection, Linker and Play Session and preserves the critical privacy, safety, truth and offline invariants. It is not ready for independent approval because those invariants are not yet enforceable or auditable through the current runtime contracts, several state-machine paths are incomplete, visual candidates expose unresolved Product choices, multi-topic evidence is inadequate, and traceability conflicts with the delivered visual artefacts.

**Final result: NOT APPROVED.**

Required next gate: Owner/contract/state-machine review followed by an independently verified update task. Human visual approval remains **PENDING**. No source issue was corrected and no Owner Decision was closed by this review.
