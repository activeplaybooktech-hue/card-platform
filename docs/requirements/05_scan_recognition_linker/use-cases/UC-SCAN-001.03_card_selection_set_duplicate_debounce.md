# UC-SCAN-001.03 — Versioned CardSelectionSet and duplicate debounce

## 1. Metadata

- Status: `PROPOSED_DERIVATION`
- Phase: `PHASE_1_SCAN_DOMAIN_AND_PRIVACY; PHASE_2_CARD_SELECTION_MODEL`
- Priority: `P0`
- Last updated: `2026-07-24`
- Production implementation: `NOT AUTHORIZED`

## 2. Capability, Feature and Use Case ID

- Capability: `CAP-07`
- Feature: `SCAN-001`
- Parent Use Case: `UC-SCAN-001`
- Derived subflow: `UC-SCAN-001.03`

## 3. Module owner

- Primary: `MOD-SCAN`
- Aggregate boundary to decide in contract task: `MOD-SCAN` versus `MOD-SESSION`
- Dependencies: `MOD-PHYSICAL; MOD-AUDIT`

## 4. Actors

- Primary: authorized Caregiver.
- System actors: validated recognition/manual source, selection command handler.
- ChildProfile is scoped context, not command principal.

## 5. Goal

Tạo, sắp xếp, validate và submit tập thẻ có version mà không tạo selection/event trùng khi camera/manual callbacks lặp hoặc cạnh tranh.

## 6. Trigger

Một validated PhysicalCardID được thêm/xóa, Caregiver reorder/assign approved roles, hoặc Caregiver submit current set vào Session.

## 7. Preconditions

- Actor/context được backend authorize nếu mutation persisted.
- PhysicalCardID đã qua edition/recall/compatibility validation.
- CardSelectionSet ID/current version tồn tại hoặc được tạo hợp lệ.
- Command có expected version, idempotency/correlation khi gọi server.
- Session ở `CARD_SELECTION` khi submit.
- Constraint/grammar profile version được xác định; OD-023/024 phải được giải quyết cho production validation tương ứng.

## 8. Success postconditions

- CardSelectionSet có version tăng đơn điệu.
- Active selection không chứa duplicate PhysicalCardID.
- Selection ghi source và validation provenance/version.
- Retry cùng intent trả cùng outcome, không tạo event/selection thứ hai.
- Successful submit khóa exact set version và chuyển Session sang `CARD_RECOGNITION` đúng một lần.

## 9. Minimum guarantee on failure

- Current committed set không bị partial update.
- Không duplicate active selection/event/audit record.
- Client nhận current safe version để reload/retry.
- Ownership/entitlement không bị thay đổi; Session không transition nếu mutation/submission thất bại.

## 10. Scope and out of scope

In scope: add/remove/reorder, version, uniqueness, debounce, item source/hybrid provenance, constraint validation, role/order decision guard, idempotency, concurrency và atomic Session submission. Out of scope: tự chọn role grammar/maximum, Linker semantics, episode/player progression và persistence schema.

## 11. Main flow

1. Nhận add intent với validated card reference, source và validation versions.
2. Xác minh actor/context và expected CardSelectionSet version.
3. Tạo normalized duplicate key.
4. Kiểm tra active selection và recent accepted intent trong versioned debounce policy.
5. Nếu không duplicate, append CardSelection theo order xác định.
6. Tăng aggregate version.
7. Commit selection, idempotency record, audit/outbox nếu áp dụng trong cùng transaction.
8. Trả safe current set/version.
9. Khi Caregiver submit, re-authorize Session và exact set version.
10. Revalidate critical edition/recall facts, uniqueness, total order, minimum/maximum và approved grammar.
11. Lock immutable submitted snapshot.
12. Atomically transition Session `CARD_SELECTION → CARD_RECOGNITION`, append audit/outbox/idempotency outcome và emit proposed `CardSelectionSubmitted`.

## 12. Alternative flows

- Remove: version guard, xóa logical selection/append change history, tăng version.
- Retry cùng idempotency key/intent: trả outcome cũ.
- Duplicate camera callback: trả `DUPLICATE_IGNORED`, giữ version/set.
- Re-add sau explicit remove và policy cho phép: tạo selection mới với provenance mới.
- Reorder: nhận complete selection-ID order, tăng version nếu valid.
- Assign roles: chỉ khi OD-023 và released grammar profile đã approved; free-text role bị từ chối.
- Hybrid: camera/manual/digital items giữ item source; aggregate source category được derive.
- Identical submit replay: trả original submission/Session outcome.

## 13. Exception flows

- Stale expected version: `SESSION_STATE_CONFLICT` hoặc module-specific version conflict, trả current version.
- Reused idempotency key khác intent: conflict, no side effect.
- Edition status stale/recalled trước commit: fail closed và không add.
- Audit/outbox failure khi bắt buộc: rollback.
- Unauthorized context: deny không xác nhận resource ngoài scope.
- Count dưới minimum hoặc vượt maximum: giữ draft editable, không transition.
- Maximum chưa được OD-024 quyết định: block production submission thay vì dùng arbitrary constant.
- Missing/invalid/stale grammar: giữ draft, không infer role/order.
- Submit/edit race hoặc Session state conflict: một winner; return current safe set/Session versions.

## 14. Business Rules

- `BR-SCAN-003`: debounce duplicate scan.
- `BR-SCAN-004`: edition/recall validation trước sử dụng.
- `BR-ENT-001`: selection không cấp quyền.
- `BR-OBS-002`: telemetry/log tối thiểu.
- `BR-SEL-001`: submitted selection version immutable.
- `BR-SEL-002`: deterministic total order and explicit reorder.
- `BR-SEL-003`: hybrid is derived provenance, not an item source.
- `BR-SEL-004`: versioned constraint profile; no unapproved maximum.
- `BR-SEL-005`: selection submission atomic with Session transition/event.
- `BR-SEL-006`: role grammar requires Owner-approved versioned profile.
- Root `AGENTS.md`: POST có idempotency và correlation.

## 15. Field validation

- Opaque selection-set/selection/card/edition IDs.
- `source` thuộc allowlist.
- `expected_version` non-negative integer.
- Validation/mapping/status versions bắt buộc cho add.
- Không nhận ownership/entitlement boolean từ client.
- Active selection count phải ≥1 để submit.
- Maximum được resolve từ approved age/profile policy; value chưa có khi OD-024 open.
- Ordered selection-ID list phải complete, unique và đúng active set.
- Role values/profile chỉ từ approved allowlist/version; blocked while OD-023 open.
- Submitted version phải match current draft version và Session state.

## 16. Authorization and recent auth

Backend xác minh authenticated adult Caregiver và exact Household/child/runtime context. Không cần recent-auth cho routine selection. Client visibility không cấp permission.

## 17. Device requirements

Device giữ local pending intent và correlation đủ để retry, nhưng không coi local set là authoritative sau server conflict. Không chứa frame.

## 18. Privacy

Selection chỉ giữ opaque card/edition/source/order/approved role/version và context tối thiểu. Không ghi frame, full public code, child media hoặc ownership inference. Telemetry không ghi ordered raw IDs. Retention theo Session/Privacy policy vẫn cần phê duyệt.

## 19. Audit

Persisted add/remove/reorder/role change cần actor/service, context, before/after version, safe references, change type, profile versions, outcome, idempotency/correlation và validation versions. Submit audit thêm submitted version và Session transition provenance. Duplicate ignored là telemetry, không tạo audit spam/domain event.

## 20. UI screens and states

- `F-028`: ordered selected summary, duplicate feedback, add/remove, explicit submit, version/constraint conflict recovery.
- `F-029`: manual add/remove, ordered summary, return/submit path and empty state.
- Role assignment/control/copy bị block bởi OD-023; numeric maximum/copy bị block bởi OD-024.
- Không tạo Linker/Player screen state.

## 21. Data read/write

- Read: CardSelectionSet current version, validated edition/status snapshot.
- Write: CardSelectionSet version và CardSelection changes.
- Write on submit: immutable submitted snapshot, Session state/version, submission/idempotency record.
- Write conditionally: idempotency record, audit/outbox.
- Không write ownership/entitlement.

## 22. Transaction boundary

Persisted add/remove/reorder/role change + version increment + mandatory audit/outbox + idempotency outcome phải commit hoặc rollback cùng nhau. Submit additionally locks snapshot, transitions Session and writes `CardSelectionSubmitted` outbox atomically.

## 23. Local atomicity

Local pending selection UI chỉ trở thành confirmed khi command commit hoặc validated local-only mode được contract cho phép. Frame/candidate lifecycle tách khỏi selection commit.

## 24. Idempotency

Key scope gồm actor, command, selection-set/Session target và key; fingerprint gồm intent, card/order/roles, profile versions và expected set/Session versions. Cùng fingerprint trả same outcome; khác fingerprint conflict.

## 25. Concurrency

Optimistic version hoặc lock serialize mutations. Concurrent same-card add có tối đa một committed selection. Concurrent add/remove/reorder không lost update. Submit/edit race có đúng một committed version outcome.

## 26. API mapping

Gap: `POST /v1/sessions/{id}/card-selections`. Contract task phải quyết định aggregate URI, add/remove/reorder/roles/submit commands, expected versions, idempotency/correlation, constraint/grammar versions và requester-safe projection. Generic append-session-event không được dùng như client-authoritative mutation.

## 27. Event mapping

- Proposed `CardSelectionUpdated` chỉ khi aggregate persisted.
- Event payload tối thiểu: aggregate ID/version, change category, safe card/edition ref, item/aggregate source, order/approved role change, profile and validation versions, correlation/provenance.
- Duplicate ignored không phát domain event thứ hai.
- Proposed `CardSelectionSubmitted` atomic với immutable set version và Session transition.
- Existing `CARD_RECOGNIZED` không thay thế selection submission event.

## 28. Error and recovery

- Duplicate: deterministic `DUPLICATE_IGNORED`, no mutation.
- Stale version: reload current set, cho retry explicit.
- Recalled/incompatible: block selection và hướng dẫn safe path.
- Audit failure: rollback/fail closed.
- Unauthorized: generic denial.
- Below minimum/above approved maximum: keep draft; no Session transition.
- OD-023/024 unresolved: requirement/contract blocker, không fabricate runtime value.
- Invalid order/role/profile: keep exact current draft and explain next action after decisions approve copy.
- Submit conflict: return current authorized set/Session state/version.

## 29. Telemetry

Add/remove/reorder/submit outcome, duplicate ignored, count bucket, conflict/retry và item/aggregate source category. Cấm ordered raw card IDs, role free text, raw code, camera frame, child PII, secret và ownership inference.

## 30. NFR

- Deterministic uniqueness.
- Retry-safe.
- No lost update.
- Same input/version/policy gives same result.
- Multi-topic/card generic.
- UI feedback không dùng “sai”, score hoặc shame.
- Submitted snapshot deterministic theo exact set/order/roles/profile versions.
- Per-Session event ordering và idempotent consumer behavior.

## 31. Gherkin

`duplicate_scan.feature`, `selection_set.feature`, `hybrid_selection.feature`, `selection_role_order.feature`, `selection_limit.feature`, `session_selection_events.feature`, `edition_recall.feature`.

## 32. Negative security

- Client cannot set ownership/entitlement.
- Duplicate/replay không tạo thêm selection/event.
- Stale client không overwrite newer set.
- Recalled edition cannot be forced by client.
- Unauthorized Household/child context denied.
- Client-supplied free-text role or maximum is denied.
- Generic session event cannot bypass selection aggregate validation.
- Stale/mismatched submitted version cannot reach Linker.

## 33. Dependencies

Validated recognition result, Physical Edition projection, authorization context, approved selection constraint/grammar profiles, idempotency store, audit/outbox and Session state machine.

## 34. Owner Decisions

- `[OWNER DECISION REQUIRED] OD-020` ảnh hưởng camera presentation, không được thay đổi uniqueness invariant.
- `[OWNER DECISION REQUIRED] OD-023`: role grammar/order semantics.
- `[OWNER DECISION REQUIRED] OD-024`: maximum combination length per age; blocker bắt buộc dù request Phase 2 chỉ nêu OD-023.

## 35. Traceability

`UC-SCAN-001.03 → BR-SCAN-003/004; BR-SEL-001…006; BR-ENT-001; BR-OBS-002 → F-028/F-029 → selection/role/order/limit/hybrid/session-event features → traceability CSV`.

## 36. Definition of Ready

- Aggregate ownership và contract mutation được phê duyệt trong task contract.
- Idempotency/version/audit behavior được review.
- OD-020 không bị implementation suy diễn.
- Edition revalidation point được xác định.
- OD-023 and OD-024 are approved before role/maximum implementation.
- Session aggregate ownership, event schema/version and compatibility path are approved.

## 37. Definition of Done

- Duplicate, replay, conflict, add/remove/reorder, hybrid, count/grammar guard, submit/event and recalled-race scenarios pass.
- Không duplicate event/selection.
- Không ownership/entitlement side effect.
- Submitted snapshot/Session transition atomicity verified in future implementation task.
- Không code/contract/database change trong task BA Phase 2.
