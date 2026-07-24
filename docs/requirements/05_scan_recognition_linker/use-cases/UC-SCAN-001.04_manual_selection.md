# UC-SCAN-001.04 — Manual, digital and hybrid card selection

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
- Derived subflow: `UC-SCAN-001.04`

## 3. Module owner

- Primary: `MOD-SCAN`
- Dependencies: `MOD-CARD; MOD-PHYSICAL; MOD-ENT; MOD-SESSION`

## 4. Actors

- Primary: authorized adult Caregiver.
- Supporting services: released card catalogue projection, Physical Edition validator, entitlement resolver when access display/use requires it.
- ChildProfile is scoped context only.

## 5. Goal

Cho người dùng chọn thẻ mà không cần camera và kết hợp camera/manual selections trong cùng versioned set một cách an toàn.

## 6. Trigger

Caregiver chọn “Chọn thẻ theo cách khác”, camera unavailable/denied/not recognized, hoặc chủ động mở `F-029`.

## 7. Preconditions

- Authorized runtime context còn hợp lệ.
- Released card catalogue projection có thể truy cập online hoặc verified offline source được phép.
- Manual selection UI không phụ thuộc camera permission.

## 8. Success postconditions

- Người dùng chọn một released card reference.
- Cùng edition/recall/compatibility validation được áp dụng.
- CardSelectionSet được cập nhật với item source `MANUAL` hoặc `DIGITAL_LIBRARY`; aggregate provenance trở thành `HYBRID` nếu set còn có source khác.
- Không ownership/entitlement mới được tạo.

## 9. Minimum guarantee on failure

- Existing CardSelectionSet không bị mất.
- Camera không tự mở lại.
- Người dùng hiểu vì sao chưa thể thêm thẻ và có safe back/retry path.
- Không paywall trực tiếp trên child-facing surface.

## 10. Scope and out of scope

In scope: open manual path, search/filter/browse released projection, empty/offline/no-access, add/remove/reorder, hybrid provenance và submit exact set version. Out of scope: commerce, claim, pricing, tự chọn role/maximum, Linker result, Player, final search ranking.

## 11. Main flow

1. Caregiver mở `F-029`.
2. Hệ thống giữ current selection set/version.
3. Hệ thống tải released card projection được authorize.
4. Caregiver search/filter/browse bằng copy đời thường.
5. Caregiver chọn một card.
6. Hệ thống resolve PhysicalCardID/edition reference.
7. Hệ thống kiểm tra edition, recall và compatibility.
8. Hệ thống chạy duplicate guard.
9. CardSelectionSet được update với source/provenance.
10. Derived aggregate source category được tính lại.
11. UI xác nhận nhẹ, giữ deterministic order và cho quay lại scan/tiếp tục selection.
12. Nếu Caregiver submit từ selection surface, same constraint/grammar/session submission flow của `UC-SCAN-001.03` được dùng.

## 12. Alternative flows

- Camera denied/unavailable/not recognized → manual trong tối đa hai thao tác.
- Digital library item có stable physical mapping → validation như camera.
- Hybrid: giữ camera selections và thêm manual/digital selection theo same aggregate/version; item source không bị đổi thành `HYBRID`.
- Reorder: explicit versioned mutation, không chỉ đổi vị trí hiển thị local.
- Submit: lock exact ordered version và transition Session only after constraints pass.
- Offline verified catalogue: chỉ dùng projection/pack đã xác minh và compatible; không suy diễn entitlement.

## 13. Exception flows

- Empty catalogue/filter: giải thích và cho xóa bộ lọc/quay lại.
- Offline data missing/stale: không hiển thị item chưa xác minh; retry online/quay lại.
- No access: không thêm usable selection; adult-safe next step ngoài child paywall.
- Recalled/retired/incompatible: block và safe guidance.
- Version conflict/duplicate: reload hoặc deterministic duplicate feedback.
- Role/order grammar required but OD-023 unresolved/stale: no inference, keep draft editable.
- Maximum unresolved or exceeded: no arbitrary client limit; block submit pending OD-024/approved profile.

## 14. Business Rules

- `BR-SCAN-002`: manual selection luôn có.
- `BR-SCAN-003`: duplicate debounce.
- `BR-SCAN-004`: edition/recall check.
- `BR-ENT-001`: Public ID/manual selection không cấp quyền.
- `BR-ENT-008`: recall safety override.
- `BR-OBS-002`: no sensitive log.
- `BR-SEL-002`: deterministic order and explicit reorder.
- `BR-SEL-003`: hybrid is derived aggregate provenance.
- `BR-SEL-004`: count uses versioned approved constraint profile.
- `BR-SEL-005`: submit atomic with Session transition/event.
- `BR-SEL-006`: role grammar is Owner/profile controlled.

## 15. Field validation

- Search query length/characters theo safe client/server policy.
- Filters only published allowlist.
- Card/edition IDs opaque and released.
- Source enum allowlisted.
- No client-provided ownership/entitlement truth.
- Selection mutation requires expected version/idempotency/correlation if persisted.
- Item source chỉ `MANUAL` hoặc `DIGITAL_LIBRARY` trong subflow này; client không gửi `HYBRID` cho một item.
- Reorder list complete/unique and exact current active selections.
- Submit count must be at least 1 and within approved maximum; maximum remains blocked by OD-024.
- Role assignment blocked until OD-023 approves grammar/profile.

## 16. Authorization and recent auth

Backend trả catalogue projection đúng actor/Household/child scope và đánh giá access khi cần. Không recent-auth cho routine browse/select. Client badges không thay backend guard.

## 17. Device requirements

Manual path hỗ trợ keyboard/switch/screen reader, large text và touch target. Không yêu cầu camera. Offline source phải verified theo Offline Content baseline; Phase 1 không triển khai pack.

## 18. Privacy

Search/filter telemetry không chứa raw child data. Không liên kết public card browse thành ownership. Camera frame không tồn tại trong manual path. Hybrid/order telemetry chỉ dùng category/count bucket, không raw ordered IDs. Selection retention theo runtime policy.

## 19. Audit

Browse/search không audit business-level. Persisted add/remove/reorder/submit audit theo `UC-SCAN-001.03`. Access denial/audit theo `MOD-ENT` policy, không lộ entitlement details cho child.

## 20. UI screens and states

- `F-029`: default, loading, empty, success/add/reorder feedback, recoverable/blocking error, offline, session expired, read-only, reduced motion, large text.
- Entry/exit với `F-028`; alias `FA-SCAN-001`.
- Final role/order UI and numeric maximum copy blocked by OD-023/024.

## 21. Data read/write

- Read: released catalogue/card/edition projection, authorized availability hint, current CardSelectionSet.
- Write: selection mutation/submission through `UC-SCAN-001.03`.
- No ownership/entitlement write.

## 22. Transaction boundary

Catalogue read side-effect free. Add/remove/reorder command transaction thuộc CardSelectionSet. Submit additionally transitions Session atomically; entitlement remains separate evaluation.

## 23. Local atomicity

Selected item chỉ hiển thị confirmed khi validation và selection update thành công. Filter/query state có thể local và không thay aggregate.

## 24. Idempotency

Repeated add intent dùng same idempotency behavior as `UC-SCAN-001.03`. Browse/search GET side-effect free.

## 25. Concurrency

Manual và camera add/reorder/submit cạnh tranh qua same aggregate version/uniqueness guard. Reload giữ current committed set, không silently discard user selection. Submit/edit race has one winner.

## 26. API mapping

- Public/edition GET gaps như `UC-SCAN-001.02`.
- Selection POST gap như `UC-SCAN-001.03`.
- Catalogue query operation phải được rà soát trong contract task; không tạo route mới tại đây.

## 27. Event mapping

- Manual fallback/open/search outcome: telemetry.
- `CardSelectionUpdated` only if persisted aggregate commit, including order change.
- `CardSelectionSubmitted` only after exact set version and Session transition commit.
- No ownership/entitlement/Linker event.

## 28. Error and recovery

- Empty/filter: clear filter.
- Offline missing/stale: reconnect or back; no unverified item.
- No access: adult-safe route; no direct child paywall.
- Recalled/retired/incompatible: block/safe guidance.
- Conflict: reload current version.
- Count/grammar invalid or unresolved: keep draft; do not transition or invent values.
- Submit conflict: reload authorized set/Session state and require explicit retry.

## 29. Telemetry

Entry source, query outcome category, filter category, item/aggregate source, count bucket, add/reorder/submit outcome, empty/offline/access category. Cấm ordered raw IDs, query chứa PII, raw child data, full public ID và camera data.

## 30. NFR

- Manual path reachable within two actions after scan error.
- Search/filter accessible and responsive.
- Same validation regardless selection source.
- No paid-item dark pattern or child upsell.
- Multi-topic/card generic.
- Same hybrid selections/order/profile version produce the same submitted snapshot.
- No hidden reorder or source change.

## 31. Gherkin

`manual_selection.feature`, `hybrid_selection.feature`, `selection_role_order.feature`, `selection_limit.feature`, `session_selection_events.feature`, `edition_recall.feature`, `privacy_negative.feature`.

## 32. Negative security

- Manual item cannot bypass recall/compatibility.
- Client cannot mark item owned/entitled.
- Unauthorized catalogue scope not exposed.
- Child surface has no direct paywall.
- Stale offline item cannot be selected as valid.
- Client `HYBRID`, role or maximum claims cannot override authoritative model/profile.
- Generic session events cannot bypass aggregate submission.

## 33. Dependencies

Released catalogue, Physical Edition projection, Effective Entitlement decision boundary, CardSelectionSet mutation and F-028/F-029 navigation.

## 34. Owner Decisions

- OD-020 only affects camera presentation, not manual availability.
- OD-021 affects verified cached metadata/offline path.
- OD-022 does not block manual stable-reference selection but still blocks decoder format.
- `[OWNER DECISION REQUIRED] OD-023` blocks role/order-specific UI and semantics.
- `[OWNER DECISION REQUIRED] OD-024` blocks numeric maximum and age-specific limit copy.

## 35. Traceability

`UC-SCAN-001.04 → BR-SCAN-002/003/004; BR-SEL-002…006; BR-ENT-001/008; BR-OBS-002 → F-029/F-028 → manual/hybrid/order/limit/session-event features → traceability CSV`.

## 36. Definition of Ready

- Catalogue projection and authorization fields reviewed.
- Entitlement display/use boundary reviewed with Ownership FRS.
- Manual copy/accessibility reviewed.
- Offline behavior does not exceed verified pack baseline.
- OD-023/024 and Session selection contract are approved before production interaction.

## 37. Definition of Done

- Manual reachable, empty/offline/no-access/recall/hybrid scenarios covered.
- Same validation/debounce as camera.
- Hybrid provenance, explicit order and exact-version submit acceptance pass.
- No child paywall or ownership inference.
- No production UI/API/schema/code changes in Phase 2.
