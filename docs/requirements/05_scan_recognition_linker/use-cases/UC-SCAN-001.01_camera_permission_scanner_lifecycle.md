# UC-SCAN-001.01 — Camera permission, lifecycle and privacy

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
- Derived subflow: `UC-SCAN-001.01`

## 3. Module owner

- Primary: `MOD-SCAN`
- Dependencies: `MOD-IAM; MOD-SESSION; MOD-AUDIT`

## 4. Actors

- Primary: authorized adult Caregiver.
- Secondary: device OS permission manager, local decoder.
- ChildProfile is context only, not an authenticated actor or consent authority.

## 5. Goal

Mở camera đúng lúc, quét cục bộ và giải phóng camera an toàn mà không lưu/upload frame mặc định.

## 6. Trigger

Caregiver chọn hành động quét thẻ tại `F-028`.

## 7. Preconditions

- App ở foreground và `F-028` visible.
- Caregiver có quyền bắt đầu/tiếp tục context hiện tại.
- Device có camera capability hoặc manual path vẫn sẵn sàng.
- Không có camera lifecycle instance khác đang chiếm flow.

## 8. Success postconditions

- Camera ở `SCANNING` hoặc đã đóng theo yêu cầu.
- Frame chỉ được dùng trong volatile buffer.
- Candidate hợp lệ được chuyển sang `UC-SCAN-001.02`; chưa có CardSelection trước validation.

## 9. Minimum guarantee on failure

- Camera được dừng/release.
- Không frame, thumbnail hoặc diagnostic attachment được lưu/upload.
- Người dùng có manual selection trong tối đa hai thao tác.
- Không ownership/entitlement/session play state bị thay đổi.

## 10. Scope and out of scope

In scope: just-in-time explanation, permission request/outcome, foreground/route lifecycle, local decode handoff, stop/manual path. Out of scope: cloud recognition, diagnostic upload, code-standard selection, Linker và Player.

## 11. Main flow

1. Hệ thống hiển thị giải thích ngắn về camera và manual alternative.
2. Caregiver chọn cho phép quét.
3. App yêu cầu OS camera permission đúng lúc.
4. OS cấp quyền; app mở camera khi màn hình visible và app foreground.
5. Frame đi qua volatile buffer tới local decoder.
6. Decoder tạo candidate, không persist frame.
7. Candidate được chuyển tới public resolution.
8. Camera tiếp tục hoặc đóng theo explicit user/lifecycle action.
9. Khi đóng/rời/background, app release capture resource và buffer.

## 12. Alternative flows

- Permission đã được cấp: bỏ qua OS prompt và mở camera.
- Caregiver chọn manual trước prompt: không yêu cầu camera.
- Camera capability không có: mở manual selection.
- Caregiver tạm dừng: camera đóng; chỉ mở lại sau explicit action.

## 13. Exception flows

- Permission denied/restricted: giải thích cách tiếp tục bằng manual hoặc mở cài đặt.
- Camera init/runtime failure: dừng resource và manual fallback.
- App background/route exit: đóng camera ngay.
- Decoder error: bỏ buffer/candidate, không lưu frame, cho thử lại/manual.

## 14. Business Rules

- `BR-SCAN-001`: không lưu camera frame mặc định.
- `BR-SCAN-002`: luôn có manual selection.
- `BR-OBS-002`: không log PII nhạy cảm/camera frame.
- `BR-ENT-001`: Public Card ID không cấp quyền.

## 15. Field validation

- Permission outcome chỉ dùng enum OS-mapped đã cho phép.
- Lifecycle action phải thuộc active screen instance.
- Candidate ID opaque và ngắn hạn.
- Decoder version/profile bắt buộc trên candidate.
- Không nhận camera frame qua API command.

## 16. Authorization and recent auth

Backend xác minh Caregiver/context trước persisted selection; OS kiểm soát camera permission. Không cần recent-auth chỉ để scan. Bất kỳ diagnostic upload tương lai cần adult gate/consent riêng và decision riêng.

## 17. Device requirements

Camera permission, foreground signal, route visibility, deterministic close/release và manual accessibility. Không yêu cầu cloud SDK hoặc provider.

## 18. Privacy

Frame/buffer là `SENSITIVE_TRANSIENT_SENSOR_DATA`; retention bằng thời gian decode/lifecycle active và phải bị discard. Permission grant không phải upload consent. Không ghi full public identifier, raw child data hoặc frame vào log.

## 19. Audit

Không audit từng frame/candidate. Persisted security/safety outcome có thể audit category/correlation theo policy; permission analytics không chứa định danh thẻ hoặc trẻ.

## 20. UI screens and states

- `F-028`: `DEFAULT`, `PERMISSION_REQUIRED`, `PERMISSION_DENIED`, `LOADING/SCANNING`, `ERROR_RECOVERABLE`, `OFFLINE`, `REDUCED_MOTION`, `LARGE_TEXT`.
- Alias source: `FA-SCAN-001`.
- Screen authority: `PROVISIONAL_PENDING_ODG_009`.

## 21. Data read/write

- Read transient: camera frame/buffer.
- Read: OS permission and device capability.
- Create ephemeral: CardRecognitionCandidate.
- No server write in camera lifecycle itself.
- No camera frame persistence.

## 22. Transaction boundary

Không có database transaction cho capture/decode. Persisted selection là transaction riêng trong `UC-SCAN-001.03`.

## 23. Local atomicity

Open/close resource và lifecycle flag phải nhất quán: không được báo camera closed khi capture còn active; candidate chỉ được publish khi thuộc active lifecycle generation.

## 24. Idempotency

Repeated close là idempotent. Repeated permission callback không mở nhiều capture instance. Candidate deduplication thuộc `UC-SCAN-001.03`.

## 25. Concurrency

Chỉ một active scanner instance cho một screen/context. Callback từ lifecycle generation cũ bị bỏ. Background/close thắng candidate callback chưa commit.

## 26. API mapping

Không có camera API. Public mapping dùng gap `GET /v1/public-cards/{publicId}` sau local decode; không upload frame.

## 27. Event mapping

- `scan_started`, `scan_stopped`, permission outcome: telemetry.
- `CardRecognized`: local candidate signal, không phải domain event trước validation.
- Không phát event cho từng frame.

## 28. Error and recovery

- Camera unavailable/init: local `ERROR_RECOVERABLE` → thử lại/manual.
- Permission denied: `PERMISSION_DENIED` → manual/settings.
- Decode failure: map `CARD_NOT_RECOGNIZED` only after appropriate attempt → retry/manual.
- Mọi recovery đóng/giải phóng resource bị lỗi.

## 29. Telemetry

Cho phép category: entry, permission requested/granted/denied, scanner opened/closed, decode outcome, manual fallback. Cấm frame, full code, child PII, activation secret và precise location.

## 30. NFR

- Camera đóng khi background/route exit.
- Không background capture.
- Manual path keyboard/screen-reader accessible.
- Reduced motion không ảnh hưởng capture.
- Không network/provider dependency cho frame decode path được duyệt.

## 31. Gherkin

`camera_permission.feature`, `scanner_lifecycle.feature`, `privacy_negative.feature`.

## 32. Negative security

- Permission denied không được bypass.
- Background callback không thêm selection.
- Camera frame không xuất hiện trong storage/log/network.
- ChildProfile không thể consent diagnostic upload.
- Public code không được chuyển thành ownership claim.

## 33. Dependencies

OS permission model, `F-028`, Scan privacy policy, public-card resolver và `UC-SCAN-001.02`.

## 34. Owner Decisions

- `[OWNER DECISION REQUIRED] OD-020`: single-card hoặc multi-card camera UX.
- `[OWNER DECISION REQUIRED] OD-022`: supported code standard ảnh hưởng decoder profile.

## 35. Traceability

`UC-SCAN-001.01 → BR-SCAN-001/002; BR-OBS-002; BR-ENT-001 → F-028 → Scan acceptance features → docs/traceability/Scan_Recognition_Linker_Traceability.csv`.

## 36. Definition of Ready

- Camera/privacy boundary được Product, Privacy và Security review.
- OD-020/022 được giải quyết trước production UI/decoder hard-code.
- Permission/manual/error copy được duyệt.
- Không có requirement upload mặc định.

## 37. Definition of Done

- Main/alternative/exception/negative scenarios pass ở requirement level.
- Lifecycle release và no-frame-persistence có bằng chứng implementation trong task sau.
- F-028 visual có human approval trong phase sau.
- Không có runtime/contract change trong task BA này.
