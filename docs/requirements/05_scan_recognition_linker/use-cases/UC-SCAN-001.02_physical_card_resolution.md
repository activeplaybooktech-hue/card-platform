# UC-SCAN-001.02 — Public Card and Physical Edition resolution

## 1. Metadata

- Status: `PROPOSED_DERIVATION`
- Phase: `PHASE_1_SCAN_DOMAIN_AND_PRIVACY`
- Priority: `P0`
- Last updated: `2026-07-24`
- Production implementation: `NOT AUTHORIZED`

## 2. Capability, Feature and Use Case ID

- Capability: `CAP-07`
- Feature: `SCAN-001`
- Parent Use Case: `UC-SCAN-001`
- Derived subflow: `UC-SCAN-001.02`

## 3. Module owner

- Primary: `MOD-SCAN`
- Authoritative dependencies: `MOD-PHYSICAL; MOD-CARD; MOD-RELEASE; MOD-SAFETY`

## 4. Actors

- Primary: authorized Caregiver.
- Systems: local decoder, public-card resolver, Physical Edition status/compatibility projection.
- ChildProfile is context only.

## 5. Goal

Biến public code đã decode thành PhysicalCardID đã xác thực và chỉ cho selection tiếp tục khi edition/recall/compatibility an toàn.

## 6. Trigger

Local decoder tạo CardRecognitionCandidate hoặc manual selection trả public/physical card reference.

## 7. Preconditions

- Candidate thuộc active scanner/manual context.
- Decoder/profile version được ghi nhận.
- Mapping/status source được authorize và có version/provenance.
- Current digital release/context được xác định để kiểm tra compatibility.

## 8. Success postconditions

- Có validated PhysicalCardID, Card Master/version, edition reference và validation provenance.
- Edition ở trạng thái runtime-eligible, không có applicable recall và compatible với release.
- Validated candidate được chuyển tới duplicate/selection handling.

## 9. Minimum guarantee on failure

- Không CardSelection usable được tạo.
- Không Linker/Player/AI generation được gọi.
- Không ownership/entitlement bị thay đổi.
- Camera frame vẫn không được lưu; manual/retry/safe-support path được cung cấp.

## 10. Scope and out of scope

In scope: normalize, resolve, mapping integrity, edition lifecycle, recall, compatibility. Out of scope: chọn code standard cuối cùng, manufacturing authoring, entitlement, Linker, episode/player.

## 11. Main flow

1. Nhận candidate với normalized public reference và decoder version.
2. Validate format theo published profile.
3. Resolve reference bằng authoritative mapping projection.
4. Nhận opaque PhysicalCardID, Card Master/version và edition reference.
5. Verify mapping provenance/version/integrity.
6. Read Physical Edition lifecycle, recall/suspension và compatibility projections trong cùng coherent snapshot.
7. Kiểm tra applicable recall/suspension trước; nếu có thì trả safety-blocking outcome và không đánh giá một trạng thái yếu hơn để thay thế.
8. Khi không có applicable recall/suspension, kiểm tra edition runtime eligibility/support lifecycle.
9. Khi edition còn runtime-eligible, kiểm tra compatibility với current digital release.
10. Chỉ khi toàn bộ precedence chain cho phép mới tạo validated recognition result và chuyển `UC-SCAN-001.03`.

### 11.1. Canonical precedence

| Priority | Condition | Outcome | Later checks |
|---:|---|---|---|
| 1 | Mapping/status provenance hoặc integrity không xác minh được | Fail closed; không có card identity usable | Dừng |
| 2 | Applicable `RECALLED` hoặc safety `SUSPENDED` | `EDITION_RECALLED`/safety guidance | Dừng; không đổi thành retired/incompatible |
| 3 | Edition ngoài approved runtime/support lifecycle | `EDITION_RETIRED` | Dừng |
| 4 | Edition/release không compatible hoặc version stale | `CARD_EDITION_INCOMPATIBLE`/version block | Dừng |
| 5 | Tất cả kiểm tra cho phép | Validated card result | Có thể đề nghị CardSelectionSet mutation |

Precedence này chỉ chọn outcome nghiêm trọng và chính xác nhất; nó không cấp ownership, entitlement hoặc quyền bỏ qua recall.

## 12. Alternative flows

- Verified cache hit: dùng khi signature/version/release/expiry hợp lệ và không che recall mới.
- Manual selection: lấy cùng mapping/edition validation bằng stable catalog reference.
- Retired nhưng còn support theo approved policy: chỉ cho tiếp tục nếu policy/version nêu rõ; hiện không được suy diễn.

## 13. Exception flows

- Malformed/unknown/ambiguous public reference: `CARD_NOT_RECOGNIZED`.
- Mapping integrity/version unavailable: fail closed; online retry/manual safe path.
- Edition `RECALLED`: block và hướng dẫn ngừng dùng.
- Edition `SUSPENDED`: fail closed theo published projection.
- Edition `RETIRED`: block hoặc supported path chỉ theo approved policy.
- Edition incompatible/stale projection: không tạo selection usable.

## 14. Business Rules

- `BR-SCAN-004`: kiểm tra edition và recall trước khi dùng.
- `BR-ENT-001`: Public Card ID không cấp quyền.
- `BR-ENT-008`: safety recall chặn nội dung bị ảnh hưởng.
- `BR-SCAN-001`: không lưu frame.
- `BR-OBS-002`: không log dữ liệu nhạy cảm.

## 15. Field validation

- Public reference theo published decoder profile; exact format chờ OD-022.
- IDs opaque, bounded và không nhận client-supplied ownership fields.
- Mapping/status/compatibility version bắt buộc.
- Edition status chỉ nhận enum published.
- Digital release ID/version phải có provenance.

## 16. Authorization and recent auth

Public metadata projection chỉ trả field đã được classify; nếu endpoint yêu cầu auth, backend xác minh runtime context. Không cần recent-auth để nhận diện. Không trả claimant, Household hoặc entitlement.

## 17. Device requirements

Thiết bị có decoder profile được phát hành; verified cache chỉ được dùng khi integrity profile được duyệt. Không direct provider call.

## 18. Privacy

Chỉ gửi normalized public reference cần thiết cho mapping; log phải mask/không ghi full value. Không gửi camera frame. Response không chứa PII, claimant hoặc activation secret.

## 19. Audit

Không audit every lookup thành business audit. Persisted `CardEditionBlocked`/safety outcome có thể audit category, edition/projection reference, actor/service, correlation và result; không ghi raw code.

## 20. UI screens and states

- `F-028`: scanning/loading, recognized/confirmed, not recognized, recalled/retired/blocking, offline.
- `F-029`: manual selection phải áp dụng cùng validation.
- Alias: `FA-SCAN-001`.

## 21. Data read/write

- Read: PublicCardMapping, CardMasterVersion projection, PhysicalEdition projection, recall/status overlay, ReleaseCompatibility policy.
- Create ephemeral: validated recognition result.
- Persist only through CardSelectionSet mutation in `UC-SCAN-001.03`.

## 22. Transaction boundary

Các GET/projection read phải tạo immutable evaluation snapshot theo versions. Selection write là transaction riêng và phải revalidate stale critical facts nếu cần.

## 23. Local atomicity

Validated result chỉ được publish khi mapping, edition, recall và compatibility đều thuộc một coherent version snapshot; partial pass không được coi success.

## 24. Idempotency

GET resolution deterministic theo normalized reference + version context. Retry không tạo side effect. Selection idempotency thuộc `UC-SCAN-001.03`.

## 25. Concurrency

Recall/status version mới hơn thắng stale result. Nếu version thay đổi giữa validation và selection commit, commit phải revalidate hoặc conflict, không silent accept. Một lifecycle/compatibility result đến muộn không được ghi đè applicable recall đã quan sát trong cùng hoặc mới hơn trusted projection.

## 26. API mapping

- Gap: `GET /v1/public-cards/{publicId}`.
- Gap: `GET /v1/physical-editions/{editionId}/status`.
- Không sửa OpenAPI trong Phase 1.

## 27. Event mapping

- Recognition candidate/outcome: local/telemetry.
- `CardEditionBlocked`: proposed audit/domain outcome only if persisted.
- Không phát ownership hoặc entitlement event.

## 28. Error and recovery

- `CARD_NOT_RECOGNIZED`: retry/manual.
- `CARD_EDITION_RECALLED`: block và safe guidance.
- `CARD_EDITION_RETIRED`: support/update guidance.
- Proposed mapping integrity/version and compatibility errors: fail closed, refresh/online/manual path.

## 29. Telemetry

Outcome categories only: recognized, not recognized, mapping unavailable, recalled, retired, incompatible, cache/online source. Cấm raw frame, full public code và child PII.

## 30. NFR

- Deterministic cùng input/version.
- Recall không bị stale cache che khuất.
- Requester-safe error không hỗ trợ enumeration.
- Multi-topic/card agnostic; không hard-code ví dụ cụ thể.
- Accessibility feedback không chỉ dùng màu.

## 31. Gherkin

`physical_card_recognition.feature`, `edition_recall.feature`, `privacy_negative.feature`.

## 32. Negative security

- Public ID không được dùng như activation secret.
- Forged/stale cache không được tạo validated result.
- Recalled/suspended/unreleased edition không được bypass từ client.
- Response không lộ claimant/ownership/Household.
- Full public code không xuất hiện trong telemetry.

## 33. Dependencies

Physical Card schema, PublicCardMapping source, Physical Edition state machine, release compatibility, safety recall projection và card master released projection.

## 34. Owner Decisions

- `[OWNER DECISION REQUIRED] OD-021`: public metadata cache signature.
- `[OWNER DECISION REQUIRED] OD-022`: supported code standard final.
- Old edition support policy không được suy diễn trong Phase 1.

## 35. Traceability

`UC-SCAN-001.02 → BR-SCAN-001/004; BR-ENT-001/008; BR-OBS-002 → F-028/F-029 → recognition/recall/privacy features → traceability CSV`.

## 36. Definition of Ready

- Contract proposal được Product/Security/Physical review.
- OD-021/022 được giải quyết trước contract/runtime.
- Recall/status precedence và requester-safe projection được duyệt.
- Edition support policy được tham chiếu nếu cho retired path.

## 37. Definition of Done

- All mapping/edition/recall/compatibility acceptance scenarios được đặc tả.
- Không có bypass ownership/entitlement.
- Contract/versioning task riêng được tạo trước implementation.
- Không sửa OpenAPI/schema/runtime trong BA task.
