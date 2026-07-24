# Scan, Physical Card Recognition & Linker Runtime — Phase 1–6 Functional Requirement Specification

- Status: `DRAFT_FOR_OWNER_REVIEW`
- Approval lock: `ACTIVE`
- Approval target: `APPROVED`
- Baseline candidate: `SCAN-RECOGNITION-LINKER-1.0`
- Approval gate record: `docs/reviews/SCAN_RECOGNITION_LINKER_FRS_APPROVAL_GATE.md`
- Phase: `PHASE_1_SCAN_DOMAIN_AND_PRIVACY; PHASE_2_CARD_SELECTION_MODEL; PHASE_3_LINKER_CORE; PHASE_4_OFFLINE_AND_COMPATIBILITY; PHASE_5_OPERATOR_LINKER; PHASE_6_VISUAL_BATCH_A_B_C_D`
- Canonical Use Cases: `UC-SCAN-001; UC-LINK-001`
- Features: `SCAN-001; LINK-001`
- Primary modules: `MOD-SCAN; MOD-LINKER; MOD-KNOW`
- Dependencies: `MOD-PHYSICAL; MOD-CARD; MOD-KNOW; MOD-SAFETY; MOD-RELEASE; MOD-CONTENT; MOD-ENT; MOD-SESSION; MOD-PACK; MOD-AUDIT; MOD-IAM`
- Requirement owner: `Product Owner`
- Human visual reviewer: `UNASSIGNED`
- Last updated: `2026-07-24`
- Production implementation: `NOT AUTHORIZED BY THIS DOCUMENTATION TASK`

## 1. Purpose

Đặc tả ranh giới nghiệp vụ có thể kiểm thử cho việc giải mã mã công khai trên thẻ vật lý, phân giải Public Card ID, kiểm tra Physical Edition/recall/compatibility, quản lý vòng đời camera, bảo vệ quyền riêng tư, chống duplicate scan, lựa chọn manual/hybrid, submit một CardSelectionSet có version và phân giải deterministic bằng relation projection đã phát hành.

Phase 3 đặc tả Linker core tới transition `CARD_RECOGNITION → COMBINATION_RESOLVED`. Phase 4 đặc tả local mapping và exact offline compatibility. Phase 5 đặc tả Operator Relation Editor, golden evidence, minimized unresolved queue, exact rule/release comparison và read-only recall impact. Phase 6 cung cấp BA visual review candidates xác định cho Batch A/B/C/D; không triển khai Player, `SCREEN_HANDOFF`, production Operator UI, API, schema, migration, RLS hoặc runtime code.

## 2. Source precedence

1. `AGENTS.md` và `docs/requirements/AGENTS.md`.
2. Owner Decision/ADR đã được phê duyệt.
3. Business Rules, Permission Matrix, State/Error Catalogue và Use Case Index hiện hành.
4. Functional Requirement đã được duyệt.
5. OpenAPI/JSON Schema/Event/Data Dictionary hiện hành.
6. Final Production Specification, UX catalogue và traceability.

Mâu thuẫn hoặc khoảng trống không được Codex tự giải quyết; chúng được giữ trong `Owner_Decision_Gaps.csv` hoặc `API_Gap_Matrix.csv`.

### 2.1. Phase 1 source baseline

Đã đối chiếu cho Phase 1:

- `AGENTS.md`, `docs/requirements/AGENTS.md`, `README_START_HERE.md` và Final End-to-End Production Specification.
- `operations/Use_Case_Index.csv`, `Business_Rules_Catalogue.csv`, `Error_Catalogue.csv`, `Screen_State_Catalogue.csv`, `State_Transition_Matrix.csv`, `API_Gap_Matrix.csv`, `Owner_Decision_Register.csv`, `Permission_Matrix.csv`, `Role_Catalogue.csv`.
- `ux/Family_App_IA.md`, `ux/Screen_Spec_Catalogue.csv`, `ux/Screen_Catalogue_Crosswalk.csv`.
- `contracts/openapi/platform-api-1.0.yaml`, `contracts/Event_Catalogue.csv`, `contracts/schemas/physical-card.schema.json`, `contracts/schemas/session-plan.schema.json`.
- `data/Data_Dictionary.md`, `data/State_Machines.md`, `security/Threat_Model.md`, `security/Data_Classification_and_Retention.md`.
- `tests/Test_Catalogue.csv`, `tests/Requirements_Traceability.csv`, `tests/golden/linker_golden_set.csv`.
- Active Playbook Calm Wonder design standard, screen deliverable contract/template, design tokens, brand rules và screen-design skill/checklist.
- Identity & Household FRS, Ownership & Entitlement FRS và Offline Content & Licensing FRS hiện hành.

### 2.2. Phase 4 source baseline

Phase 4 kế thừa Product-signed Offline Content & Licensing baseline, gồm `Offline_Content_Licensing_FRS.md`, `Business_Rules.csv`, `Cross_Module_Contract_Boundaries.md`, `Pack_Compatibility_Model.md`, `Integrity_and_Signing_Requirements.md`, `Contract_Gap_Matrix.csv`, `P0_Decision_Status.csv`, các offline/recall/fallback acceptance features và hai manifest schema hiện hành. Baseline bắt buộc một atomically `ACTIVE` verified immutable generation; runtime không được đọc staging/partial/failed/quarantined/recalled/revoked hoặc retained last-known-good generation chưa active.

### 2.3. Phase 5 source baseline

Phase 5 đối chiếu `operations/Operator_Console_IA.md`, O-003/O-008/O-025/O-027/O-033 trong Screen Catalogue, Role/Permission Matrix, release/recall state transitions, `tests/golden/linker_golden_set.csv`, `Relation_Projection_Model.md`, Operator Linker acceptance hiện hành và Product-signed Offline recall/operator distribution Use Cases. Source giữ nguyên: AI Agent không approve/publish/recall; O-003 sở hữu queue chung; O-008 sở hữu Linker investigation/editor; O-027/Safety sở hữu recall; release approval/publish là workflow riêng.

### 2.4. Phase 6 source baseline

Phase 6 kế thừa bốn Screen Requirements F-028/F-029/F-030/O-008, Active Playbook Calm Wonder standard/deliverable contract/template, design tokens, canonical raster brand assets, screen-design skill/schema/checklist và toàn bộ Business Rule/Error/Permission/traceability của Phase 1–5. Render dùng static HTML fixture tổng hợp xác định và Playwright với Chromium cục bộ; không camera, network, production service, AI generation hoặc production data.

## 3. Canonical boundary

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
Play Session                   [Player remains outside Scan/Linker]
```

Các invariant:

- Scan không phải Linker và không phải Player.
- Camera nhận diện được mã không chứng minh ownership hoặc entitlement.
- Public Card ID chỉ định danh thẻ/Card Master/edition.
- Scan không tạo OwnershipRight, HouseholdAccessGrant hoặc Effective Entitlement.
- Entitlement là guard độc lập do `MOD-ENT` đánh giá ở ranh giới sử dụng nội dung.
- `SCREEN_HANDOFF` thuộc Play Session, không thuộc Scan.

## 4. Phased scope

### In scope

- Public Card ID và PhysicalCardID.
- Decoder capability, camera permission và camera lifecycle.
- Public Card Resolution.
- Physical Edition lookup, status, recall và release compatibility.
- Versioned CardSelectionSet ở mức logical model.
- Duplicate debounce.
- Manual/digital selection làm đường đi bắt buộc.
- Privacy, logging, telemetry, retention và diagnostic-consent boundary.
- Screen Requirements `F-028` và `F-029`.
- Owner Decisions `OD-020`, `OD-021`, `OD-022` ở trạng thái mở.

### Out of scope

- Linker semantic resolution, truth/safety/age routing và relation graph.
- Episode selection, playback, autoplay, `SCREEN_HANDOFF` và Play Session lifecycle.
- Ownership claim, activation secret, commerce hoặc paywall.
- Offline Linker pack và offline license implementation.
- Operator authoring/release workflows.
- Chọn chuẩn mã cuối cùng, cache signature profile hoặc camera UX single/multi trước Owner Decision.
- Phase 1 không tự tạo visual evidence; prototype, screenshot và manifest được bàn giao trong Phase 6; human visual approval vẫn pending.
- Production API/OpenAPI/JSON Schema/event schema/database/migration/RLS/code.

### Phase 2 — Card Selection Model

In scope:

- CardSelectionSet aggregate, item provenance và immutable submitted version.
- Deterministic total order và explicit reorder command.
- Role/order grammar decision frame, không tự chọn option (`OD-023`).
- Minimum `1` selection từ baseline và maximum-card constraint profile.
- Hybrid selection derived từ nhiều item sources.
- Atomic selection submission vào Session và proposed selection events.
- F-028/F-029 CTA/state/error/traceability delta.

Blocked:

- `[OWNER DECISION REQUIRED] OD-023`: role grammar/order semantics.
- `[OWNER DECISION REQUIRED] OD-024`: maximum combination length per age. OpenAPI `maxItems=6` không phải Owner approval.

Out of scope vẫn giữ nguyên:

- Chọn role enum, maximum number hoặc age thresholds.
- Linker normalization/resolution và Play Session sau `CARD_RECOGNITION`.
- Sửa `session-plan.schema.json`, `session-event.schema.json`, Event Catalogue hoặc OpenAPI.

### Phase 3 — Linker Core

In scope:

- Normalize exact immutable submitted CardSelectionSet.
- Released RelationProjection và LinkerRuleSet eligibility/compatibility.
- TruthScope và baseline ResolutionType.
- Safety precedence trước age/mode routing.
- Age band, learning mode, RealityMode và language-mode boundary.
- Deterministic ResolutionResult, content/access axes và approved fallback reference.
- Resolution provenance, atomic Session transition, audit/outbox/idempotency và `CardCombinationResolved` gap.
- Screen Requirements `F-030` và `O-008`.

Blocked:

- `[OWNER DECISION REQUIRED] OD-023`: role/order grammar.
- `[OWNER DECISION REQUIRED] OD-024`: maximum combination length by age.
- `[OWNER DECISION REQUIRED] OD-025`: deterministic diversity seed/routing.
- `[OWNER DECISION REQUIRED] ODG-LINK-001`: canonical RealityMode/imaginary confirmation.
- `[OWNER DECISION REQUIRED] ODG-LINK-002`: extended semantic types.
- `[OWNER DECISION REQUIRED] ODG-LINK-003`: entitlement sequencing.
- `[OWNER DECISION REQUIRED] ODG-LINK-004`: resolution/audit retention.
- `[OWNER DECISION REQUIRED] ODG-LINK-005`: valid relation without episode.
- Offline version compatibility is handled by Phase 4's exact active-generation rule; `ODG-LINK-006` remains a contract gap rather than an open compatibility choice.

Out of scope:

- Creating/editing/publishing production relation data.
- Selecting Product options for RealityMode, semantic types, entitlement order, retention or no-episode behavior.
- Runtime AI, vector truth, content generation, episode playback, autoplay or `SCREEN_HANDOFF`.
- OpenAPI, JSON Schema, Event Catalogue/schema, persistence/migration/RLS and production code.

### Phase 4 — Offline and Compatibility

In scope:

- Local Public Card mapping và Physical Edition/status lookup từ đúng một pack generation đã được xác minh và atomically active.
- Immutable `OfflineScanLinkerContext` pin exact pack/generation, manifest/file-set digests, release, mapping/status, relation/rule, safety/routing/fallback, recall, access/license snapshot và `SessionContentLease`.
- Exact release/rule/projection/mapping compatibility; không trộn generation, release hoặc retained last-known-good.
- Highest trusted recall version đã quan sát trên device thắng cached allow cho exact affected scope.
- Missing local data classification và honest safe fallback; không đoán mapping, không tạo semantic result/episode, không gọi AI.
- Reconnect reconciliation trước một affected new start.

Inherited decisions:

- Chỉ một generation `ACTIVE` được runtime nhìn thấy.
- `CRITICAL_IMMEDIATE`, `HIGH_SAFE_BOUNDARY` và `STANDARD_BLOCK_NEXT_START` là recall enforcement severity; hành vi phiên đang chạy và `SCREEN_HANDOFF` vẫn do Play Session sở hữu.
- Ed25519/RFC 8785/SHA-256 và exact release/manifest binding được kế thừa từ Offline Content & Licensing; Phase 4 không sửa schema.

Blocked:

- `[OWNER DECISION REQUIRED] OD-021`: final trust profile cho public metadata cache.
- `[OWNER DECISION REQUIRED] ODG-OFF-001`: canonical local mapping/status coverage và versioned contract.
- `[OWNER DECISION REQUIRED] ODG-OFF-002`: numeric recall freshness/disconnected-duration policy.
- `[OWNER DECISION REQUIRED] ODG-OFF-003`: cross-pack/multi-release combination policy.
- `ODG-LINK-006`: exact active-generation treatment đã kế thừa, nhưng manifest/local contract gap chưa được đóng.

### Phase 5 — Operator Linker

In scope:

- Relation draft editor với immutable released parent, optimistic versioning và field/evidence validation.
- Versioned deterministic golden-set run và per-case/axis diff.
- Minimized unresolved work projection ở ranh giới O-003/O-008.
- Exact read-only rule/projection/release/golden/recall comparison.
- Exact-scope recall-impact assessment và governed handoff.
- Workforce authorization, separation of duties, audit/outbox/idempotency và O-008 requirement delta.

Invariants:

- Draft, `VALID`, golden pass và queue link không phải approval/publish/runtime truth.
- Queue observation không tự tạo relation; queue chỉ được semantic-resolved khi một compatible published release được quan sát.
- Comparison không select active/publish/rollback release.
- Recall impact không issue, broaden, narrow, clear, supersede recall hoặc chọn active-session severity.
- AI Agent và relation author self-approval bị deny/audit.

Blocked:

- `ODG-OPS-LINK-001`: golden-set governance/approval/lifecycle/multi-topic coverage.
- `ODG-OPS-LINK-002`: unresolved intake/dedupe/priority/SLA/closure/retention.
- `ODG-OPS-LINK-003`: relation-specific workforce permissions and separation.
- `ODG-OPS-LINK-004`: recall-impact completeness and restricted-detail projection.
- `OD-061`: independent release approver.

### Phase 6 — Visual Batch A/B/C/D

In scope:

- Batch A: Scan, permission, recognition, duplicate feedback và manual fallback.
- Batch B: Card selection workspace và factual/contextual/imaginary Linker results.
- Batch C: Safety, recall, entitlement-safe, offline, large-text và reduced-motion states.
- Batch D: Operator Relation/Linker editor, golden evidence, unresolved empty view, comparison và recall-impact handoff.
- Runnable deterministic prototype, real PNG, screen manifests, gallery, accessibility/trust review packet và visual acceptance trace.

Blocked:

- F-029 `READ_ONLY`: entitlement sequencing và adult access copy.
- F-030 `READ_ONLY`: entitlement/no-episode action và copy.
- F-030 `CONFIRMATION`: RealityMode/imaginary confirmation policy.
- Human visual approval remains `PENDING`; Codex không tự approve hoặc tạo reviewer.

## 5. Actors and authorization boundary

| Actor | Capability | Constraint |
|---|---|---|
| `R-CAREGIVER` | Bắt đầu/dừng camera, chọn thẻ thủ công, thêm/xóa/reorder và submit selection trong exact Session được phép | Không claim ownership; role/maximum không được client quyết định; backend xác minh Household/child/Session scope |
| Adult authenticated | Cho phép camera theo cơ chế OS; có thể chủ động gửi chẩn đoán nếu có consent riêng | Consent camera không đồng nghĩa consent upload |
| ChildProfile | Không phải Auth User | Không cấp camera permission, không consent upload, không sở hữu thẻ |
| `MOD-SCAN` device component | Decode frame tạm thời và tạo candidate | Không persist/upload frame; không quyết định entitlement |
| `MOD-PHYSICAL` | Trả edition/status/compatibility projection đã phát hành | Là nguồn edition; không quyết định ownership |
| `MOD-CARD` | Trả public card metadata đã phát hành | Không trả draft hoặc secret |
| `MOD-ENT` | Đánh giá quyền sử dụng khi capability cần | Không được suy ra từ Public Card ID |

Backend/Core API là authorization boundary cho mọi read/write server-side. Việc control hiển thị trên client không thay thế authorization.

## 6. Domain concept catalogue

| Concept | Purpose | Invariants | Owner |
|---|---|---|---|
| `PublicCardReference` | Giá trị công khai đọc từ thẻ | Không phải secret, ownership proof hoặc entitlement token | `MOD-PHYSICAL` |
| `PhysicalCardID` | Stable logical identity của thẻ/edition mapping | Không chứa PII; không tự cấp quyền | `MOD-PHYSICAL` |
| `PhysicalEditionReference` | Phiên bản vật lý và release compatibility | Phải kiểm tra status/recall trước selection usable | `MOD-PHYSICAL` |
| `CardRecognitionCandidate` | Kết quả decode chưa được xác nhận | Ephemeral; không phải fact bền vững trước validation | `MOD-SCAN` |
| `CardSelection` | Thẻ đã được validation và người dùng chọn | Có source, ordinal, edition/status snapshot | `MOD-SCAN` |
| `CardSelectionSet` | Tập selection có version | Không chứa duplicate active PhysicalCardID; update optimistic | `MOD-SCAN`/`MOD-SESSION` boundary |
| `SelectionSource` | Item source `CAMERA`, `MANUAL` hoặc `DIGITAL_LIBRARY`; `HYBRID` là aggregate provenance | Source không làm thay đổi nghĩa/entitlement | `MOD-SCAN` |
| `SelectionRole` | Profile-governed semantic label | Không phải authorization role; enum/requirement chờ OD-023 | `MOD-SCAN`/`MOD-LINKER` boundary |
| `SelectionConstraintProfile` | Minimum, maximum, grammar, order và version | Minimum 1; maximum chờ OD-024; grammar chờ OD-023 | `MOD-SESSION`/Product policy |
| `CardSelectionSubmission` | Immutable accepted set version | Atomic với Session transition và event | `MOD-SESSION` |
| `ReleaseCompatibility` | Kết quả so edition với release đang dùng | Deterministic trên cùng versioned inputs | `MOD-PHYSICAL` |
| `CombinationRequest` | Immutable normalized Linker input | Exact submitted snapshot; no client truth/safety authority | `MOD-LINKER` |
| `CombinationSignature` | Deterministic semantic lookup identity | Preserves approved order/roles/grammar versions | `MOD-LINKER` |
| `RelationProjection` | Runtime read model built from approved relations | Published, immutable, compatible and provenance-complete | `MOD-RELEASE`/`MOD-LINKER` |
| `LinkerRuleSet` | Released truth/safety/routing/tie-break rules | No draft or in-place released mutation | `MOD-KNOW` |
| `TruthScopeDecision` | Released truth classification | Never inferred from similarity or age routing | `MOD-LINKER` |
| `RealityMode` | Factual/imaginative presentation intent if approved | Distinct from SessionPlan learning mode; blocked by ODG-LINK-001 | `MOD-SESSION`/Product policy |
| `SafetyDecision` | Released safety result | Evaluated before age/mode; no client override | `MOD-SAFETY`/`MOD-LINKER` |
| `AgeModeDecision` | Approved presentation route | Cannot widen truth or weaken safety | `MOD-LINKER` |
| `ContentAvailabilityDecision` | Compatible episode/fallback availability | Separate from semantic truth and entitlement | `MOD-CONTENT` |
| `ResolutionResult` | Immutable deterministic typed result | Baseline type plus separate safety/routing/content/access and provenance | `MOD-LINKER` |
| `ResolutionProvenance` | Reproducibility/audit context | Exact input and release/rule/projection versions; privacy-minimized | `MOD-LINKER`/`MOD-AUDIT` |
| `OfflineScanLinkerContext` | Immutable offline trust and compatibility boundary | One active verified generation; exact coherent mapping/status/release/rule/safety/routing/fallback/recall/lease tuple | `MOD-PACK` with `MOD-SCAN`/`MOD-LINKER` |
| `LocalPublicCardMappingProjection` | Resolve Public Card ID without network | Verified exact mapping only; no ownership/entitlement and no guessed substitution | `MOD-PACK`/`MOD-SCAN` |
| `LocalLinkerRuleBundle` | Resolve combinations offline | Released exact relation/rule/safety/routing bundle from the pinned generation only | `MOD-PACK`/`MOD-LINKER` |
| `SessionContentLease` | Pin content context for an attempt/session | Exact generation/release/license snapshot; cannot expose non-active generation | `MOD-PACK`/`MOD-SESSION` |
| `LocalRecallProjection` | Apply trusted recall offline | Highest trusted version observed on device wins cached allow for exact scope | `MOD-PACK`/`MOD-SAFETY` |
| `KnowledgeRelationDraftVersion` | Versioned authoring source | Released parent immutable; changes create new draft; never runtime eligible directly | `MOD-KNOW` |
| `LinkerGoldenSetVersion` | Govern deterministic expected cases | Immutable exact version/digest; lifecycle and approval pending Owner decision | `MOD-KNOW`/QA |
| `LinkerGoldenRun` | Reproducible validation evidence | Pins complete tuple; pass never approves/publishes | Validation service |
| `UnresolvedQueueItem` | Minimized investigation work projection | No child/Household data; cannot create/close truth directly | O-003/O-008 boundary |
| `RuleReleaseComparison` | Exact read-only diff | Both tuples pinned; unknown stays unknown; no release command | `MOD-KNOW`/`MOD-RELEASE` |
| `RecallImpactAssessment` | Exact-scope affected/unknown analysis | Read-only; no recall/release action | `MOD-SAFETY`/`MOD-RELEASE` |
| `CaregiverFallback` | Approved released safe fallback | No runtime generation | `MOD-CONTENT` |

Chi tiết logical model nằm tại `Scan_Domain_Model.md`, `Card_Selection_Model.md`, `Relation_Projection_Model.md`, `TruthScope_and_Reality_Mode.md` và `Linker_Resolution_Model.md`.

## 7. Public Card ID requirements

1. Decoder chỉ tạo `CardRecognitionCandidate`; resolver mới xác nhận mapping.
2. Giá trị công khai phải được chuẩn hóa và validate theo profile được phát hành.
3. Public Card Resolution phải trả tối thiểu opaque PhysicalCardID, Card Master/version reference, Physical Edition reference và projection version.
4. Unknown, malformed, ambiguous hoặc stale mapping phải fail closed và cho manual selection.
5. Response không trả activation secret, ownership, claimant, Household hoặc internal risk data.
6. Public Card ID không được dùng làm activation credential.
7. `OD-022` đang mở; không hard-code chuẩn mã production từ enum hiện hành.

## 8. Physical Edition requirements

1. Sau Public Card Resolution và trước khi selection usable, hệ thống phải kiểm tra edition state, recall và release compatibility.
2. `RECALLED` phải chặn sử dụng thẻ bị ảnh hưởng và cung cấp hướng dẫn an toàn.
3. `SUSPENDED` phải fail closed theo projection phát hành; không tự coi là `RELEASED`.
4. `RETIRED` không đồng nghĩa recall; hành vi hỗ trợ edition cũ cần policy đã duyệt.
5. Edition chưa `RELEASED` không được dùng trong runtime.
6. Compatibility phải được tính từ versioned release bounds, không từ client guess.
7. Lookup offline chỉ hợp lệ khi dùng cache/pack đã xác minh; profile chữ ký vẫn bị chặn bởi `OD-021`.

## 9. Camera lifecycle requirements

```text
IDLE
  → PERMISSION_REQUIRED
  → READY
  → SCANNING
  → CANDIDATE_DETECTED
  → VALIDATING_CARD
  → CARD_CONFIRMED
  → SCANNING | CLOSING
  → CLOSED
```

- `PERMISSION_DENIED`, `NOT_RECOGNIZED`, `EDITION_RECALLED`, `EDITION_RETIRED` và `ERROR_RECOVERABLE` là nhánh an toàn.
- Camera chỉ active khi màn hình visible, app foreground và người dùng đang ở flow scan.
- Dừng camera khi rời màn hình, app background, permission bị thu hồi, có lỗi blocking hoặc người dùng chọn manual.
- Không giữ frame, thumbnail hoặc buffer ngoài nhu cầu decode tạm thời.
- Không tự mở lại camera sau khi người dùng đã dừng hoặc chuyển manual.
- Single-card/multi-card presentation bị chặn bởi `OD-020`; domain vẫn xử lý từng validated candidate theo thứ tự xác định.

## 10. Privacy and security requirements

1. Camera frame xử lý tạm thời trên thiết bị và không lưu/upload mặc định (`BR-SCAN-001`).
2. Telemetry/log không chứa camera frame, thumbnail, raw child data, activation secret hoặc full public identifier (`BR-OBS-002`).
3. Camera permission phải được giải thích đúng lúc; permission grant không phải consent cho diagnostic upload.
4. Diagnostic attachment chỉ được xem xét trong flow người lớn chủ động, consent riêng, data preview/minimization và retention đã được phê duyệt; hiện `OUT_OF_SCOPE`.
5. Recognition candidate chưa validation không được ghi thành domain fact.
6. Mapping cache phải có integrity, release/version binding và expiry; exact signature profile chờ `OD-021`.
7. Client không được gọi provider/camera cloud service trực tiếp.
8. Privacy/Legal phải phê duyệt retention trước production; không có phê duyệt thì fail closed, không giữ vô thời hạn.

## 11. Manual selection requirements

1. Manual selection luôn có sẵn trong tối đa hai thao tác sau lỗi scan (`BR-SCAN-002`).
2. Manual path không phụ thuộc camera permission.
3. Search/filter chỉ dùng metadata đã phát hành; không ưu tiên item trả phí mà người dùng không có quyền.
4. Manual selection phải qua cùng edition/recall/compatibility validation như camera selection.
5. Source `MANUAL` không được làm giảm safety/recall checks.
6. Empty/offline/no-access state phải nêu rõ bước tiếp theo và điều gì chưa thay đổi.
7. Child-facing surface không hiển thị paywall trực tiếp.

## 12. Duplicate debounce requirements

1. Cùng PhysicalCardID nhận liên tục trong một cửa sổ ngắn chỉ tạo một selection effect (`BR-SCAN-003`).
2. Debounce key tối thiểu gồm normalized PhysicalCardID và active CardSelectionSet identity/version.
3. Candidate duplicate không tạo CardSelection, domain event hoặc analytics success lần hai.
4. UI có thể phản hồi nhẹ rằng thẻ đã được chọn; không dùng trạng thái “sai”.
5. Exact debounce duration là server/device policy versioned, không hard-code trong FRS.
6. Sau khi người dùng xóa thẻ hoặc cửa sổ/policy cho phép, scan lại có thể tạo selection mới theo version guard.
7. Concurrent camera/manual add phải được serialize hoặc conflict/reload, không tạo duplicate active selection.

## 13. CardSelectionSet requirements

1. Mỗi set có opaque ID, Session/context reference, monotonic version, status và ordered selections.
2. Mỗi selection có PhysicalCardID, edition reference, immutable item source, ordinal và validation provenance/version.
3. `HYBRID` được derive khi active items đến từ nhiều source; không phải item source thứ tư.
4. Add/remove/reorder/role assignment/submit là explicit versioned commands.
5. Server-side mutation dùng idempotency/correlation; retry cùng intent trả cùng outcome.
6. Persisted mutation atomic với mandatory audit/outbox; duplicate no-op không phát domain event.
7. Submit yêu cầu ít nhất một selection, inherited từ State Transition Matrix.
8. Maximum per age do versioned constraint profile quyết định và bị chặn bởi `OD-024`; không dùng `maxItems=6` như quyết định sản phẩm.
9. Role và order semantics bị chặn bởi `OD-023`; role không được infer từ scan order, UI order hoặc topic.
10. Submitted version immutable và atomic với Session transition `CARD_SELECTION → CARD_RECOGNITION`.
11. SelectionSet không phải ownership ledger, entitlement result hoặc Linker resolution.
12. Chỉ exact submitted version đã validation mới được downstream consume.

## 14. Error contract

Baseline giữ nguyên:

- `CARD_NOT_RECOGNIZED`
- `CARD_EDITION_RETIRED`
- `CARD_EDITION_RECALLED`
- `SESSION_STATE_CONFLICT`
- `PUBLIC_ID_NOT_ACTIVATION_CODE`

Phase 1 phân loại thêm ở mức requirement:

- Camera permission required/denied là UI state, không mặc nhiên là HTTP error.
- Duplicate ignored là deterministic state/effect, không phải failure.
- Camera unavailable/init failure là local recoverable error.
- Mapping integrity/version failure là blocking cho cached lookup và chuyển sang online/manual path.

Phase 2 proposal:

- `SELECTION_COUNT_BELOW_MINIMUM`: draft remains editable.
- `SELECTION_LIMIT_EXCEEDED`: blocked until OD-024 defines the evaluated maximum.
- `SELECTION_ORDER_INVALID` và `SELECTION_ROLE_INVALID`: contract errors only after OD-023 approves grammar.
- `SELECTION_VERSION_CONFLICT`: requester-safe current version; may map to existing `SESSION_STATE_CONFLICT`.
- `SELECTION_SUBMISSION_CONFLICT`: no partial Session transition/event.

Phase 3:

- `LINKER_UNRESOLVED`, `LINKER_SAFETY_BLOCKED` và `LINKER_RELEASE_MISMATCH` được bảo toàn từ source.
- `LINKER_SAFETY_BLOCKED` có xung đột contract: Error Catalogue dùng HTTP 403 trong khi OpenAPI 200 response enum chứa `SAFETY_BLOCKED`.
- `LINKER_RULES_NOT_AVAILABLE`, `LINKER_INPUT_INVALID`, `LINKER_RESOLUTION_CONFLICT`, `LINKER_AUDIT_WRITE_FAILED` và provenance failure là proposed contract gaps.
- `LINKER_AGE_MODE_BLOCKED`, `LINKER_CONTENT_NOT_AVAILABLE` và `LINKER_OFFLINE_DATA_MISSING` là orthogonal proposed outcomes, không tự thêm vào ResolutionType enum.

Phase 4:

- `OFFLINE_MAPPING_NOT_AVAILABLE`: exact mapping/status entry absent from the active verified generation; no guessed substitute.
- `OFFLINE_MAPPING_INTEGRITY_FAILED`: signature/digest/binding failure is blocking.
- `OFFLINE_CONTEXT_VERSION_MISMATCH`: pinned mapping/release/projection/rule/safety/routing/fallback tuple is not coherent.
- `OFFLINE_PACK_RECALLED` and `OFFLINE_RECALL_STATE_CONFLICT`: highest observed trusted recall blocks exact affected scope and requires reconciliation.
- `OFFLINE_FALLBACK_NOT_AVAILABLE`: no semantic result, episode or AI generation when both required released data and approved fallback are absent.

Phase 5:

- `RELATION_DRAFT_VERSION_CONFLICT`: reload current draft; never overwrite a concurrent commit.
- `GOLDEN_SET_VERSION_MISMATCH` and `GOLDEN_SET_VALIDATION_FAILED`: no review eligibility, approval or release effect.
- `UNRESOLVED_QUEUE_DATA_UNAVAILABLE` and `UNRESOLVED_QUEUE_ITEM_STALE`: keep drafts/releases unchanged and refresh the minimized projection.
- `RULE_RELEASE_COMPARE_INCOMPLETE`: unknown evidence remains explicit; do not claim equality/compatibility.
- `RECALL_IMPACT_INCOMPLETE`: block safety/release conclusion and hand off to the governed workflow.
- `REVIEW_SELF_APPROVAL_DENIED` and `AGENT_APPROVAL_FORBIDDEN`: deny and audit.

Chi tiết nằm tại `Error_Catalogue.csv`.

## 15. API and contract impact

OpenAPI 1.0 chưa có API riêng cho:

- `GET /v1/public-cards/{publicId}`
- `GET /v1/physical-editions/{editionId}/status`
- `POST /v1/sessions/{id}/card-selections`
- `GET /v1/linker/resolutions/{id}`
- `POST /v1/linker/resolutions/{id}/select-mode`
- `GET /v1/linker/rules/version`

Phase 1–5 chỉ ghi proposal; không sửa OpenAPI/JSON Schema. Existing runtime endpoint vẫn thiếu provenance/selection context. Phase 4 còn thiếu local trust contracts. Phase 5 ghi internal gaps cho relation draft/validation, golden catalogue/run, unresolved queue, rule/release comparison và recall-impact assessment; không invent production route. Mọi command tương lai phải có idempotency/correlation, actor/resource binding, expected version khi mutation và error mapping.

## 16. Events, audit and telemetry

- `CardRecognized`: local/telemetry candidate; không phải domain event nếu chưa validation/persistence.
- `CardSelectionUpdated`: chỉ là domain event nếu CardSelectionSet là aggregate persisted và mutation commit.
- `CardSelectionSubmitted`: proposed Session/domain event, atomic với locked set version và transition sang `CARD_RECOGNITION`.
- Existing `CARD_RECOGNIZED` không được dùng để ngầm biểu diễn selection submission.
- `CardEditionBlocked`: audit/domain outcome khi persisted workflow cần bằng chứng; không chứa raw public ID.
- Telemetry tối thiểu: scan start/stop, permission outcome, recognition outcome category, manual fallback, duplicate ignored, edition block category.
- Audit bắt buộc cho security/safety-relevant persisted outcomes; UI-only/transient scan không tạo audit spam.
- `CardCombinationResolved` được bảo toàn là canonical event, nhưng schema hiện hành thiếu resolution ID/version, submitted selection, normalization/grammar, truth/safety/routing, release/projection/rule/content và audit provenance.
- `LinkerResolutionStarted`/`LinkerResolutionFailed` chỉ là audit/telemetry outcomes trừ khi một aggregate change thật được phê duyệt.
- `ImaginaryModeSelected` bị block bởi ODG-LINK-001 và chỉ là domain event nếu durable mode state thực sự commit.
- Result persistence, Session transition, audit/outbox/idempotency và success event phải atomic.
- `OfflineScanLinkerContextValidated`/`Rejected` và `offline_data_missing` là proposed audit/telemetry outcomes; không tự tạo aggregate mới.
- `PackRecallApplied` được tiêu thụ từ Offline Content & Licensing, không phát lại thành một event cạnh tranh.
- Offline `CardCombinationResolved` phải ghi pack/generation/manifest/file-set verification, mapping/status, recall and lease provenance; không chứa license token, raw local path hoặc restricted rule body.
- `RelationDraftSaved`, `RelationValidationCompleted`, `LinkerGoldenRunCompleted` và `UnresolvedQueueItemLinked` là proposed versioned outcomes.
- `RuleReleaseCompared` và `RecallImpactAssessed` là audit/telemetry evidence only; chúng không change active release hoặc recall.
- Chưa có canonical unresolved-intake event; không phát một durable event cho mỗi child observation trước Owner/privacy approval.

## 17. UI scope

- `F-028`: quét thẻ, permission, camera lifecycle, duplicate feedback, edition block, chuyển manual.
- `F-029`: chọn thẻ thủ công, search/filter, empty/offline/error, add/remove selection.
- Cả hai màn hiển thị current ordered set và explicit submit action bằng copy đời thường; role-specific UI và numeric limit copy bị block bởi OD-023/024.
- `FA-SCAN-001` được bảo toàn là source alias, không tạo Screen ID mới.
- `F-030`/`FA-LINK-001`: resolving và năm baseline result types cùng version mismatch; content/access/offline outcomes là proposed orthogonal states.
- `O-008`: relation draft/validation/read-only released behavior; operator/AI Agent không tự approve hoặc publish.
- Phase 5 mở rộng O-008 với golden evidence, minimized unresolved investigation, exact comparison và read-only recall impact; O-003 vẫn sở hữu generic queue, O-027 sở hữu recall và O-025 sở hữu release action.
- `F-031`, Player và `SCREEN_HANDOFF` thuộc Play Session, không thuộc Linker.
- F-028/F-029/F-030 offline states chỉ mô tả available/missing/mismatch/recall truth từ pinned context; không hiển thị technical version IDs hoặc claim rằng disconnected recall state là globally current.
- Screen authority giữ `PROVISIONAL_PENDING_ODG_009`.
- Phase 6 prototype/render/manifest đã tạo cho các state không bị Owner Decision chặn; human visual approval vẫn `PENDING/UNASSIGNED` và không có approved baseline.

## 18. NFR

- Privacy by default và data minimization.
- Decoder/candidate processing không phụ thuộc mạng nếu capability local có sẵn; authoritative mapping vẫn theo verified source.
- Cùng normalized input, mapping version và edition/release versions phải cho cùng validation outcome.
- Dừng camera hữu hiệu khi lifecycle exit; không background capture.
- Duplicate handling deterministic và không tạo side effect trùng.
- Submitted selection snapshot deterministic theo set/order/role/constraint/profile versions.
- Submit/edit race có một winner; không partial Session transition.
- Same complete combination/age/mode/language/release/rule/projection tuple produces the same ResolutionResult and released references.
- Missing deterministic precedence produces a conflict, never random/database-order selection.
- Safety evaluation precedes age/mode routing.
- Resolution provenance is complete and privacy-minimized.
- Semantic truth remains separate from content/offline/access availability.
- `UNRESOLVED` never calls runtime AI generation.
- Offline resolution uses exactly one active verified generation and one immutable `SessionContentLease`.
- Missing/mismatched local data never falls through to staging, quarantine, recalled/revoked, another release or retained last-known-good.
- Highest trusted recall version observed on device wins cached allow for exact scope; reconnect reconciliation completes before a new affected start.
- A disconnected device cannot claim global recall freshness; active-session recall action is delegated to Play Session severity policy.
- Operator golden/comparison results are deterministic for the exact pinned tuples.
- Unresolved queue data is minimized and cannot expose child/Household identity or create truth automatically.
- Missing comparison/impact evidence remains unknown and blocks conclusions.
- Relation editor commands use expected versions, idempotency, correlation and mandatory audit/outbox.
- Draft/golden/queue/impact operations cannot approve, publish, recall or change runtime state.
- Accessibility: touch target tối thiểu 44×44, large text, reduced motion, screen-reader feedback.
- Không runtime generative AI/media.

## 19. Owner Decisions

| Decision | Question | Current treatment | Status |
|---|---|---|---|
| `OD-020` | Single-card hay multi-card camera UX? | Domain xử lý tuần tự từng candidate; UI mode production bị chặn | `OPEN` |
| `OD-021` | Chữ ký cho public metadata cache? | Chỉ cho verified online projection; offline cache production bị chặn | `OPEN` |
| `OD-022` | Chuẩn mã hỗ trợ cuối cùng? | Decoder capability abstraction; không chọn QR/Data Matrix/family khác | `OPEN` |
| `OD-023` | Role grammar/order của thẻ vật lý? | Preserve total order; no role enum or semantic order inference | `OPEN` |
| `OD-024` | Maximum combination length per age? | Minimum 1 inherited; maximum remains unset and submission cannot rely on `maxItems=6` | `OPEN_BLOCKING_DEPENDENCY` |
| `OD-025` | Deterministic diversity routing seed? | No unapproved variation; unresolved tie fails closed | `OPEN` |
| `ODG-LINK-001` | Canonical RealityMode và imaginary confirmation? | Do not merge golden `FACT`, SessionPlan modes or F-030 label | `OWNER_DECISION_REQUIRED` |
| `ODG-LINK-002` | Conditional/process/sequence type hay relation kind? | Baseline enum remains unchanged | `OWNER_DECISION_REQUIRED` |
| `ODG-LINK-003` | Entitlement trước hay sau semantic resolution? | Keep truth/access separate; grant nothing | `OWNER_DECISION_REQUIRED` |
| `ODG-LINK-004` | Resolution/audit retention? | Minimize and disallow indefinite production default | `BLOCKING_PRODUCTION_RETENTION` |
| `ODG-LINK-005` | Valid relation nhưng chưa có episode? | Preserve semantic result; approved fallback only | `OWNER_DECISION_REQUIRED` |
| `ODG-LINK-006` | Offline rule-version compatibility? | Exact active verified generation/release tuple inherited from signed Offline baseline; canonical manifest/local contract still missing | `PHASE_4_TREATMENT_INHERITED_CONTRACT_GAP_REMAINS` |
| `ODG-OFF-001` | Canonical local mapping/status coverage and versioned contract? | Require exact verified mapping/status entry; fail safely when absent | `OWNER_DECISION_REQUIRED` |
| `ODG-OFF-002` | Numeric recall freshness/disconnected-duration policy? | Use highest trusted version observed; make no global freshness claim | `OWNER_DECISION_REQUIRED` |
| `ODG-OFF-003` | Cross-pack or multi-release combination policy? | Do not combine; one coherent active generation only | `OWNER_DECISION_REQUIRED` |
| `OD-061` | Who is the independent release approver? | O-008 cannot approve/publish; external release workflow remains blocked for final actor mapping | `OPEN` |
| `ODG-OPS-LINK-001` | Golden-set ownership/lifecycle/coverage? | Current three-row file is a source fixture only; pin exact version/digest and do not approve | `OWNER_DECISION_REQUIRED` |
| `ODG-OPS-LINK-002` | Unresolved intake/dedupe/priority/SLA/closure/retention? | Minimized projection only; no automatic truth, ranking or numeric SLA | `OWNER_DECISION_REQUIRED` |
| `ODG-OPS-LINK-003` | Relation/golden/queue/impact command permissions and separation? | Least privilege; Agent/self-approval denied; backend enforcement required | `OWNER_DECISION_REQUIRED` |
| `ODG-OPS-LINK-004` | Recall-impact completeness/restricted-detail contract? | Unknown/incomplete blocks conclusion; O-008 remains read-only | `OWNER_DECISION_REQUIRED` |

## 20. Acceptance and traceability

Acceptance Phase 1–6 nằm trong `tests/acceptance/scan_recognition_linker/` và trace tại `docs/traceability/Scan_Recognition_Linker_Traceability.csv`. Phase 6 bổ sung `visual_batches.feature`, manifest-level state trace, gallery và review packet; không thay đổi production contract/runtime.

## 21. Phase 1 exit criteria

- [ ] Product Owner review bốn child Use Case Scan.
- [ ] `OD-020`, `OD-021`, `OD-022` vẫn được hiển thị rõ là `OPEN` hoặc có quyết định thật.
- [ ] Public ID không bị mô tả là ownership/entitlement.
- [ ] Camera frame không có persistence/upload mặc định.
- [ ] Manual selection và duplicate debounce có acceptance.
- [ ] Edition/recall/compatibility xảy ra trước selection usable.
- [ ] Hai Screen Requirement đủ 20 mục và đúng 15 state.
- [ ] Không có contract/schema/runtime change.
- [ ] Human visual approval không bị Codex tự suy diễn.

### Phase 2 exit criteria

- [ ] CardSelectionSet và immutable submission model được Product/Session/Scan review.
- [ ] OD-023 có quyết định thật trước role/order production UI/contract.
- [ ] OD-024 có quyết định thật trước maximum-card validation/copy.
- [ ] Hybrid provenance không biến thành safety/ownership/entitlement bypass.
- [ ] Session submission event atomic, ordered, idempotent và có provenance.
- [ ] Existing session contracts được ghi gap, không bị sửa trong task BA.

### Phase 3 exit criteria

- [ ] Bốn child Use Case Linker giữ trạng thái `PROPOSED_DERIVATION`.
- [ ] Runtime chỉ đọc relation projection/rules đã phát hành và compatible.
- [ ] Truth/safety hoàn tất trước age/mode routing; client không override safety.
- [ ] Imaginary khác factual bằng visible/accessibility language.
- [ ] UNRESOLVED không gọi AI generation.
- [ ] Same complete version tuple cho deterministic result; unresolved tie fails closed.
- [ ] ResolutionResult và CardCombinationResolved có proposal provenance/version/audit đầy đủ.
- [ ] Semantic truth không bị gộp với content/offline/access availability.
- [ ] F-030 và O-008 đủ 20 mục/15 state; visual vẫn chưa được Codex tự approve.
- [ ] OD-023/024/025 và ODG-LINK-001..006 không bị Codex tự đóng.
- [ ] Không sửa OpenAPI/schema/event contract/runtime/database.

### Phase 4 exit criteria

- [ ] Offline Scan/Linker chỉ đọc một atomically active verified immutable generation.
- [ ] Public Card mapping, edition/status, relation/rules, safety/routing/fallback and recall form one exact coherent tuple.
- [ ] No staging/quarantine/partial/failed/recalled/revoked/LKG or cross-release data mixing.
- [ ] Highest trusted recall version observed on device wins cached allow for exact scope.
- [ ] Disconnected UI makes no global recall-freshness claim.
- [ ] Missing mapping/status/rule/safety/routing/content/fallback fails safely without guessing, AI or episode.
- [ ] Reconnect reconciliation blocks a new affected start until complete.
- [ ] Active-session recall severity and `SCREEN_HANDOFF` remain Play Session responsibilities.
- [ ] `CardCombinationResolved` proposal includes offline pack/generation/verification/recall/lease provenance.
- [ ] OD-021, ODG-LINK-005/006 and ODG-OFF-001..003 remain visible and are not self-decided.
- [ ] No OpenAPI/schema/event contract/runtime/database/prototype/render change.

### Phase 5 exit criteria

- [ ] Released relations remain immutable; change creates a new draft lineage.
- [ ] `VALID` and golden pass are evidence only, never approval/publish/runtime truth.
- [ ] Golden runs pin complete set/draft/projection/rule/release/recall/runner/schema tuple.
- [ ] Current three-row golden source is not misrepresented as a governed production set.
- [ ] Unresolved projection excludes child/Household/raw runtime data and cannot auto-create a relation.
- [ ] Queue link/editor action cannot mark semantic resolution; only a compatible published release may be observed as resolved.
- [ ] Rule/release comparison is exact, read-only and preserves unknown fields.
- [ ] Recall impact preserves exact scope, blocks on unknown dependencies and cannot issue/clear recall.
- [ ] O-003/O-008/O-025/O-027 authority boundaries remain distinct.
- [ ] AI Agent/self-approval and released in-place edits are denied/audited.
- [ ] O-008 remains 20-section/15-state compliant; Phase 6 visual approval remains `PENDING`.
- [ ] OD-061 and ODG-OPS-LINK-001..004 remain visible and are not self-decided.
- [ ] No OpenAPI/schema/Event Catalogue/runtime/database/golden-source/prototype/render change.

### Phase 6 exit criteria

- [x] Scan, Linker và Play Session vẫn là ba boundary riêng.
- [x] Public Card ID recognition không được mô tả như ownership hoặc entitlement.
- [x] Deterministic runnable source và real PNG được tạo cho mọi applicable state.
- [x] Non-applicable states không có screenshot giả.
- [x] Manifest giữ đúng 15 state, exact source/render paths và human approval `PENDING`.
- [x] User-facing language gate chạy trên visible/accessibility copy trước capture.
- [x] No autoplay, wrong-answer, child paywall, runtime AI hoặc client safety override.
- [x] O-008 validation không bị coi là approval/publish/recall authority.
- [ ] Owner ký state mapping và OD-020…023 theo authority hiện hành.
- [ ] Human accessibility/device review hoàn tất.
- [ ] Human visual reviewer phê duyệt hoặc yêu cầu sửa actual review candidates.

## 22. FRS approval lock

### 22.1. Fail-closed rule

Module chỉ được đổi metadata sang `Status: APPROVED` khi **tất cả** điều kiện sau cùng đạt `PASS` trong cùng một approval review hiện hành:

1. `BLOCKER = 0`.
2. `MAJOR = 0`.
3. `OD-020`, `OD-021`, `OD-022` và `OD-023` đều có trạng thái `CLOSED` hoặc `PROVISIONAL_SIGNED`; bản provisional phải có người có thẩm quyền, ngày ký, phạm vi, thời hạn/review trigger và evidence thật.
4. Coverage `UC-SCAN-001 = 100%`.
5. Coverage `UC-LINK-001 = 100%`.
6. Mọi Business Rule thuộc `BR-SCAN-*` và `BR-LINK-*` có ID duy nhất, statement/requirement, source và status đầy đủ.
7. State mapping được Owner duyệt; không còn source state one-to-many hoặc conflation chưa được xử lý.
8. API/event gaps được xác định đầy đủ, có owner và disposition; việc nhận diện gap không tự sửa hoặc phê duyệt contract.
9. Offline behavior rõ cho verified active generation, compatibility, version mismatch, missing data, recall và safe stop.
10. Camera privacy/no-persistence và recall precedence/recovery rõ, có negative evidence.
11. Gherkin P0 được validator xác định chạy qua và có báo cáo kiểm chứng.
12. Visual evidence P0 đầy đủ cho các state/variant áp dụng; không còn render bị chặn; accessibility/device review và human visual approval có bằng chứng thật.
13. Multi-topic regression được xác nhận bằng fixture tổng hợp được quản trị; không dùng một topic/example làm bằng chứng tổng quát.
14. Traceability đầy đủ theo chuỗi `Use Case → Business Rule → Screen/State/variant → Prototype → PNG → Acceptance → implementation task → human approval`.

Nếu bất kỳ điều kiện nào trở lại `FAIL`, `PARTIAL`, `BLOCKED`, `PENDING`, hết hiệu lực hoặc thiếu bằng chứng, approval lock tự động giữ/mở lại và FRS không được mô tả là approved baseline.

### 22.2. Current lock evaluation

Nguồn đánh giá hiện hành là `docs/reviews/SCAN_RECOGNITION_LINKER_FRS_APPROVAL_GATE.md`, review gốc `docs/reviews/SCAN_RECOGNITION_LINKER_INDEPENDENT_REVIEW.md` và evidence re-check `docs/reviews/SCAN_RECOGNITION_LINKER_REMEDIATION_REVIEW.md`.

Tại ngày `2026-07-24`, gate **không đạt**. Evidence re-check hiện không còn documentation remediation finding ở mức BLOCKER/MAJOR, coverage và validator đã PASS, nhưng named independent reviewers chưa chấp nhận disposition; `OD-020..023` chưa đóng/ký provisional; state mapping chưa được Owner ký; multi-topic chưa được Knowledge/QA xác nhận; accessibility/device và human visual approval vẫn pending. Vì vậy metadata `APPROVED` bên dưới chưa có hiệu lực.

### 22.3. Inactive approval metadata template

Chỉ Product Owner được kích hoạt record này sau khi approval gate có kết quả `PASS` toàn bộ. Codex/AI Agent không được điền người duyệt, ngày duyệt hoặc chuyển trạng thái:

```text
Status: APPROVED
Baseline: SCAN-RECOGNITION-LINKER-1.0
Approved by: Product Owner
BA reviewer: <named human reviewer>
Privacy reviewer: <named human reviewer>
Knowledge reviewer: <named human reviewer>
UX reviewer: <named human reviewer>
Approval date: <YYYY-MM-DD>
Approval evidence: <immutable review/sign-off reference>
```

Current effective metadata:

```text
Status: DRAFT_FOR_OWNER_REVIEW
Approval lock: ACTIVE
Baseline candidate: SCAN-RECOGNITION-LINKER-1.0
Approved by: PENDING_PRODUCT_OWNER
BA reviewer: PENDING
Privacy reviewer: PENDING
Knowledge reviewer: PENDING
UX reviewer: PENDING
Approval date: PENDING
```
