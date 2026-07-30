# Mẫu Yêu cầu Chức năng

> Mẫu này dành cho requirement chi tiết của một Use Case trong tương lai. Thay mọi placeholder bằng nội dung có căn cứ từ nguồn. Không được xóa mục; chỉ dùng `Không áp dụng - <lý do>` khi có giải trình. Đánh dấu hành vi chưa được quyết định bằng `[OWNER DECISION REQUIRED]` và giả thuyết tạm thời bằng `[ASSUMPTION]`. Nếu Use Case có bất kỳ giao diện/trạng thái cho người dùng hoặc người vận hành, bộ Screen Requirement và visual deliverable liên quan tự động trở thành một phần của task requirement; không chờ người giao task nhắc lại.

## 1. Siêu dữ liệu

| Trường | Giá trị |
|---|---|
| Capability ID | `<CAP-XX>` |
| Feature ID | `<FEATURE-ID>` |
| Use Case ID | `<UC-DOMAIN-NNN>` |
| Tiêu đề | `<Tên Use Case>` |
| Miền / khối vận hành | `<miền và khối vận hành>` |
| Module owner chính | `<MOD-*>` |
| Module phụ | `<MOD-*; MOD-*>` |
| Mức ưu tiên | `<P0/P1/P2/BACKLOG/UNASSIGNED>` |
| Trạng thái requirement | `<DRAFT/REVIEW/BLOCKED/APPROVED>` |
| Tham chiếu nguồn | `<tài liệu, mục, ID>` |
| Owner Decision | `<OD-*>` |
| Có UI | `<YES/NO>`; nếu `NO` phải chỉ ra sequence/state/data-flow/operational diagram thay thế |
| Screen Requirement / visual backlog | `<docs/design/...; dòng backlog>` |
| Plane | `<TRUST_LAYER/WONDER_LAYER/NOT_APPLICABLE>` |
| Gherkin dự kiến | `<tests/acceptance/...feature>` |
| Task Codex dự kiến | `<CODEX-*>` hoặc `TASK BRIEF REQUIRED` |
| Người biên soạn / người rà soát | `<role, không phải giả định cá nhân>` |
| Phiên bản / ngày | `<phiên bản; YYYY-MM-DD>` |

## 2. Mục đích và phạm vi

### 2.1 Mục tiêu

`<Kết quả nghiệp vụ quan sát được đối với actor.>`

### 2.2 Trong phạm vi

- `<Hạng mục trong phạm vi>`

### 2.3 Ngoài phạm vi

- `<Nội dung loại trừ rõ ràng>`

### 2.4 Nguyên tắc không được đánh đổi

- `<Các ràng buộc chương trình áp dụng, bao gồm an toàn trẻ em, phê duyệt của con người và tách biệt quyền sở hữu>`

### 2.5 Source of truth cho giao diện

Nếu Use Case có UI, ghi rõ tài liệu/phiên bản theo đúng thứ tự:

1. Functional Requirement và Use Case đã được duyệt.
2. Business Rule, Permission/State/Error Catalogue và Owner Decision đã được duyệt.
3. Active Playbook Calm Wonder Design Standard, token canonical và brand asset đã được cung cấp.
4. Prototype/component chạy được với fixture xác định.
5. Screenshot PNG render từ chính source đó.
6. Human-approved visual regression/golden baseline.

Ảnh UI tạo sinh độc lập không được dùng làm source of truth hoặc acceptance evidence. Mọi concept được task cho phép phải ghi `CONCEPT_ONLY` và nằm ngoài tài liệu nghiệm thu.

## 3. Tác nhân

| Tác nhân | Loại | Mã vai trò / định danh dịch vụ | Trách nhiệm | Quyền bắt buộc | Ghi chú |
|---|---|---|---|---|---|
| `<Tác nhân chính>` | `<con người/hệ thống/nhà cung cấp>` | `<R-*/dịch vụ>` | `<trách nhiệm>` | `<quyền>` | `<phạm vi>` |

Xác định tác nhân chính, tác nhân hỗ trợ, nhà cung cấp bên ngoài và định danh hệ thống/dịch vụ. Trẻ có thể là người tham gia nhưng tuyệt đối không phải Auth User.

## 4. Điểm kích hoạt

`<Sự kiện nghiệp vụ hoặc hành động của tác nhân khởi tạo Use Case.>`

## 5. Điều kiện trước

| ID | Điều kiện | Điểm thực thi | Kết quả khi không đáp ứng |
|---|---|---|---|
| `PRE-01` | `<điều kiện>` | `<backend/client/workflow>` | `<error hoặc trạng thái bị chặn>` |

## 6. Điều kiện sau

### 6.1 Đảm bảo khi thành công

- `<Trạng thái được lưu bền vững và event được phát>`

### 6.2 Đảm bảo tối thiểu khi thất bại

- `<Nội dung không thay đổi, có thể khôi phục hoặc có thể audit>`

## 7. Luồng chính

| Bước | Tác nhân | Hành động | Phản hồi hệ thống | Chuyển trạng thái | Dữ liệu / sự kiện |
|---|---|---|---|---|---|
| `MF-01` | `<actor>` | `<hành động>` | `<phản hồi>` | `<từ -> đến>` | `<đọc/ghi/event>` |

## 8. Luồng thay thế

### `AF-01 - <tên>`

| Bước | Điều kiện | Hành vi | Điểm quay lại / kết quả |
|---|---|---|---|
| `AF-01.1` | `<điều kiện>` | `<hành vi>` | `<bước hoặc kết quả>` |

Khi áp dụng, phải bao gồm offline, phương án thủ công dự phòng, accessibility, người dùng hủy và luồng dùng provider thay thế được hỗ trợ.

## 9. Luồng ngoại lệ

### `EF-01 - <tên>`

| Bước | Lỗi / mối đe dọa | Hành vi hệ thống | Khôi phục | Mã lỗi | Audit |
|---|---|---|---|---|---|
| `EF-01.1` | `<lỗi>` | `<fail closed / fallback>` | `<retry/compensate/escalate>` | `<ERROR_CODE>` | `<event>` |

Khi liên quan, phải bao phủ trường hợp từ chối authorization, trạng thái không hợp lệ, request trùng lặp, xung đột concurrency, provider timeout, asset hỏng, xác minh chữ ký thất bại, thiếu dữ liệu, recall và lỗi một phần.

## 10. Quy tắc nghiệp vụ

| Mã quy tắc | Cách áp dụng requirement | Điểm thực thi | Tham chiếu kiểm thử |
|---|---|---|---|
| `<BR-*>` | `<cách áp dụng rule>` | `<backend/workflow/database/client display>` | `<scenario>` |

Không đưa vào business rule mới nếu không có nguồn hoặc nhãn khoảng trống/quyết định rõ ràng.

## 11. Quyền và phân quyền

| Hành động | Tác nhân / vai trò | Quyết định | Thực thi tại backend | Phạm vi dữ liệu | Xác thực tăng cường / kiểm soát kép |
|---|---|---|---|---|---|
| `<hành động>` | `<role>` | `<ALLOW/DENY/LIMITED/DUAL_CONTROL>` | `<policy/service guard>` | `<tenant/family/artifact>` | `<điều kiện>` |

Khả năng hiển thị trên UI không phải là authorization. Ghi RLS là defense-in-depth khi áp dụng. Xác định biện pháp ngăn tự phê duyệt và confused deputy.

## 12. Màn hình, trạng thái và bằng chứng thiết kế

### 12.1 Quy tắc tự động và phân lớp

- Nếu Use Case có UI, tạo hoặc cập nhật Screen Requirement theo `docs/design/SCREEN_REQUIREMENT_TEMPLATE.md`, backlog trực quan và traceability liên quan trong cùng task requirement.
- Chọn đúng plane: **Trust Layer** cho phụ huynh, tài khoản, Household, commerce, ownership, device, privacy và Operator Console; **Wonder Layer** cho Child Play, Scan, Card Portal, Learning Stage, Object Alive và Journey Constellation.
- Trust Layer phải sạch, rõ, chính xác, minh bạch, tiết chế màu và không dark pattern. Wonder Layer phải cho trẻ quyền lựa chọn phù hợp, một hành động chính, điểm dừng tự nhiên, không quảng cáo/paywall/streak/leaderboard/autoplay/infinite feed hoặc phản hồi gây xấu hổ.
- Tỷ trọng cảm xúc định hướng: 70% bình tĩnh, 20% rõ ràng, 8% tò mò, 2% kỳ diệu. Không trình bày tỷ trọng này như bằng chứng khoa học hoặc kết quả đã được người dùng xác nhận.
- Luồng chơi luôn duy trì `SCREEN_HANDOFF`. Authorization phải thực thi ở backend; việc ẩn hoặc vô hiệu hóa nút không phải kiểm soát quyền.

### 12.2 Danh mục màn hình

| Screen ID | Tên màn hình | Plane | Actor | Mục đích | Điểm vào | Điểm thoát | Primary CTA | Hành động phụ | Requirement file | Backlog row | Owner Decision / blocker |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `<SCREEN-ID>` | `<tên>` | `<TRUST_LAYER/WONDER_LAYER>` | `<actor>` | `<mục tiêu>` | `<entry>` | `<success/cancel/session-expiry>` | `<một hành động chính>` | `<tối đa các hành động cần thiết>` | `<path>` | `<screen_id>` | `<OD-* / blocker>` |

Screen ID phải lấy từ catalogue canonical. Khi hai catalogue hoặc schema xung đột, ghi `[OWNER DECISION REQUIRED]`; không tự phát minh ID canonical để làm hết blocker.

### 12.3 Đối chiếu 20 nội dung bắt buộc cho từng màn hình

| STT | Nội dung | Vị trí/bằng chứng trong Screen Requirement |
|---:|---|---|
| 1 | Screen ID | `<tham chiếu>` |
| 2 | Mục đích màn hình | `<tham chiếu>` |
| 3 | Actor | `<tham chiếu>` |
| 4 | Điểm vào | `<tham chiếu>` |
| 5 | Điểm thoát | `<tham chiếu>` |
| 6 | Primary CTA | `<tham chiếu>` |
| 7 | Hành động phụ | `<tham chiếu>` |
| 8 | Authorization tại backend | `<guard/policy/permission>` |
| 9 | Dữ liệu đọc/ghi | `<entity/field/classification>` |
| 10 | Business Rule | `<BR-*>` |
| 11 | Ánh xạ lỗi | `<ERROR_CODE>` |
| 12 | Telemetry | `<signal; giới hạn PII>` |
| 13 | Quy tắc responsive | `<viewport/layout>` |
| 14 | Component inventory | `<component/token/accessibility>` |
| 15 | State Matrix | `<15 state bên dưới>` |
| 16 | `EMOTIONAL AND TRUST DESIGN` | `<mục bắt buộc bên dưới>` |
| 17 | Visual Design Evidence | `<prototype/manifest/render>` |
| 18 | Acceptance accessibility | `<scenario/check evidence>` |
| 19 | Phê duyệt trực quan bởi con người | `<reviewer/evidence/status>` |
| 20 | Traceability | `<Use Case -> ... -> human approval>` |

Không được đánh dấu màn hình đủ requirement nếu thiếu một trong 20 nội dung; `Không áp dụng` phải có lý do dựa trên nguồn.

### 12.4 Authorization, dữ liệu, quy tắc, lỗi và telemetry theo màn hình

| Screen ID | Hành động | Backend authorization | Dữ liệu đọc/ghi | Business Rule | Error mapping | Telemetry và giới hạn PII |
|---|---|---|---|---|---|---|
| `<SCREEN-ID>` | `<action>` | `<guard/policy>` | `<entity/field>` | `<BR-*>` | `<ERROR_CODE>` | `<signal/redaction>` |

### 12.5 State Matrix bắt buộc

Mỗi màn hình phải có đủ đúng 15 dòng dưới đây. Cột `Áp dụng` chỉ nhận `APPLICABLE` hoặc `NOT APPLICABLE`; mọi dòng phải có lý do. `OFFLINE=APPLICABLE` có thể chỉ yêu cầu giải thích an toàn, chặn hoặc read-only, không mặc nhiên cho phép ghi offline.

| State ID | Áp dụng | Lý do | Trigger/điều kiện vào | Nội dung và trạng thái hệ thống | Primary action | Recovery/điểm thoát | Render/acceptance evidence |
|---|---|---|---|---|---|---|---|
| `DEFAULT` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `LOADING` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `EMPTY` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `SUCCESS` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `ERROR_RECOVERABLE` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `ERROR_BLOCKING` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `OFFLINE` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `PERMISSION_REQUIRED` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `PERMISSION_DENIED` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `SESSION_EXPIRED` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `READ_ONLY` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `CONFIRMATION` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `DESTRUCTIVE_CONFIRMATION` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `REDUCED_MOTION` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |
| `LARGE_TEXT` | `<APPLICABLE/NOT APPLICABLE>` | | | | | | |

### 12.6 Responsive và component inventory

| Screen ID | Viewport bắt buộc | Quy tắc bố cục/scroll/safe area | Component | Token/component source | State | Accessibility |
|---|---|---|---|---|---|---|
| `<SCREEN-ID>` | `<390x844; 360x800; 430x932; 1024x1366; 1440x1024; 1280x800 theo plane>` | `<rule>` | `<component>` | `<canonical source>` | `<state>` | `<focus/label/touch target>` |

Không tự thêm font file chưa được Owner duyệt. Dùng binary **Be Vietnam Pro Variable** đã ghim trong `ap_design_system`, body 16–18 px, label 14–16 px, không quá bốn font weight; touch target tối thiểu 44×44 và ưu tiên 48×48. Logo chỉ dùng asset được cung cấp trên nền sáng; nhu cầu SVG, nền trong hoặc bản đảo màu phải ghi `[OWNER DECISION REQUIRED]`.

### 12.7 Prototype, render và screen manifest

| Screen ID | Prototype/component source | Fixture | Render method | `screen-manifest.json` | Token version | Brand asset | Viewport | Render file | Trạng thái |
|---|---|---|---|---|---|---|---|---|---|
| `<SCREEN-ID>` | `<static HTML/Storybook/Flutter source>` | `<synthetic deterministic fixture>` | `<Playwright/golden/BLOCKED_TOOLING>` | `<path>` | `<version>` | `<đường dẫn asset được cung cấp/canonical>` | `<WxH>` | `<SCREEN_ID>__<STATE_ID>__<VIEWPORT>__v<NUMBER>.png` | `<DRAFT/REVIEW/BLOCKED/APPROVED>` |

Ghi riêng trạng thái phê duyệt của brand asset (`PROVISIONAL_RASTER_MASTERS`, trạng thái khác có nguồn, hoặc `[OWNER DECISION REQUIRED]`); đường dẫn asset không tự chứng minh asset đã được phê duyệt production.

Trong BA phase dùng static HTML và token thật. Chỉ render Playwright nếu môi trường đã có; thiếu công cụ thì ghi `BLOCKED_TOOLING`, không tự cài package và không tuyên bố đã có PNG. Screenshot phải được render từ đúng source; không dùng ảnh UI tạo sinh độc lập hoặc dữ liệu production.

### 12.8 Visual Design Evidence

Nhúng mọi render của state áp dụng và ghi rõ:

- Screen ID và State ID.
- Source path và source version/commit.
- Manifest path.
- Token version và brand asset.
- Viewport và tên file render.
- Acceptance scenario.
- Trạng thái `DRAFT`, `REVIEW`, `BLOCKED` hoặc `APPROVED`.
- Human reviewer và bằng chứng review nếu `APPROVED`.

Không nhúng một “màn hình đẹp” duy nhất rồi bỏ loading, error, offline, permission hoặc accessibility state áp dụng.

### 12.9 Accessibility, trust, child-safety và ethical-conversion acceptance

- [ ] Text thường đạt tương phản tối thiểu 4.5:1; text lớn tối thiểu 3:1.
- [ ] Focus rõ, screen-reader label đầy đủ và không dùng màu làm tín hiệu duy nhất.
- [ ] Touch target, `LARGE_TEXT`, `REDUCED_MOTION`, caption/transcript được kiểm tra khi áp dụng.
- [ ] Quyền camera/microphone/dữ liệu được giải thích đúng lúc và đúng kiến trúc thực tế.
- [ ] Không dark pattern, khẩn cấp giả, review/badge/claim giả hoặc child-directed commerce.
- [ ] Giá, chu kỳ, gia hạn, hủy và hậu quả sau hủy rõ khi áp dụng và chỉ dựa trên quyết định đã duyệt.
- [ ] Trẻ không bị gây tội lỗi, so sánh, xếp hạng, phản hồi làm xấu hổ hoặc thúc ép tiếp tục.
- [ ] Có điểm dừng/quay lại/hủy an toàn; `SCREEN_HANDOFF` được kiểm tra cho Play Mode.

### 12.10 Cổng phê duyệt trực quan bởi con người

| Screen ID | State/viewport | Visual status | Human reviewer | Bằng chứng/biên bản | Ngày | Baseline/golden | Ghi chú |
|---|---|---|---|---|---|---|---|
| `<SCREEN-ID>` | `<state; viewport>` | `<DRAFT/REVIEW/BLOCKED/APPROVED>` | `<người/role có thẩm quyền; không được AI tự điền>` | `<path/reference>` | `<YYYY-MM-DD>` | `<NOT_CREATED/APPROVED_BASELINE>` | `<finding>` |

AI Agent không được tự chuyển visual sang `APPROVED`, tự tạo reviewer, hoặc tạo visual regression/golden baseline trước human approval. Thiếu reviewer hoặc evidence là blocker, không phải `ASSUMPTION`.

## EMOTIONAL AND TRUST DESIGN

Phần này phải được trả lời riêng cho từng `<SCREEN_ID>` và giữ nguyên các tiêu đề con sau.

### Desired emotional state

Người dùng cần cảm thấy gì khi vào màn hình?

### Primary perceived risk

Người dùng có thể lo lắng điều gì?

### Trust evidence

Màn hình cung cấp bằng chứng hoặc sự minh bạch nào? Không tạo trust claim/badge nếu chưa có nguồn.

### Cognitive-load budget

- Có bao nhiêu nhóm thông tin?
- Có bao nhiêu lựa chọn chính?
- Hành động quan trọng nhất là gì?

### Autonomy

Người dùng có thể chọn, bỏ qua, quay lại, hủy hoặc dừng thế nào?

### Competence

Giao diện giúp người dùng biết mình đang làm đúng thế nào?

### Relatedness

Ngôn ngữ và phản hồi thể hiện sự hỗ trợ thế nào?

### Delight moment

Có cần khoảnh khắc kỳ diệu không? Nếu có, nó phục vụ mục tiêu gì và phương án Reduced Motion là gì?

### Ethical conversion

Nếu liên quan mua hàng, giá, chu kỳ, ngày gia hạn, tự động gia hạn, cách hủy và hậu quả sau hủy đã rõ chưa? Có dark pattern không?

### Child safety

- Có dữ liệu trẻ không?
- Có parent gate không?
- Có quảng cáo hoặc thương mại hướng tới trẻ không?

### Exit feeling

Người dùng cần cảm thấy gì khi rời màn hình?

## 13. Kiểm tra hợp lệ

| Mã kiểm tra | Trường / aggregate | Quy tắc | Điểm thực thi | Lỗi |
|---|---|---|---|---|
| `VAL-01` | `<trường>` | `<ràng buộc>` | `<API/domain/database>` | `<ERROR_CODE>` |

## 14. Đọc và thay đổi dữ liệu

| Entity / aggregate | Module owner | Thao tác | Trường / phân loại | Bất biến | Retention / deletion |
|---|---|---|---|---|---|
| `<entity>` | `<MOD-*>` | `<read/create/append/version>` | `<trường; phân loại>` | `<bất biến>` | `<chính sách hoặc quyết định>` |

Nội dung đã release, entitlement và lịch sử audit phải tuân thủ ngữ nghĩa append-only/versioning đã được phê duyệt. Không đặt dữ liệu trẻ em bị cấm vào payload JSON dùng chung.

## 15. Ranh giới giao dịch (transaction)

Mô tả:

- các thao tác ghi atomic và thao tác ledger/outbox;
- thao tác bên ngoài nằm ngoài transaction;
- hành vi compensation;
- commit point và đảm bảo khi thất bại;
- kiểm tra authorization và audit bắt buộc phải fail closed.

## 16. Tính an toàn khi gọi lặp (idempotency)

| Command / callback | Key | Phạm vi | Cùng key + cùng payload | Cùng key + payload khác | Retention |
|---|---|---|---|---|---|
| `<operation>` | `<key>` | `<actor/aggregate>` | `<trả lại kết quả trước>` | `<conflict>` | `<policy>` |

## 17. Xử lý đồng thời (concurrency)

| Tình huống | Cơ chế phát hiện xung đột | Guard | Hành vi kỳ vọng | Test |
|---|---|---|---|---|
| `<tình huống>` | `<optimistic lock/unique lease/serial workflow>` | `<version/key>` | `<winner/loser/retry>` | `<scenario>` |

Khi áp dụng, phải bao gồm các tình huống race về activation trùng lặp, payment callback đồng thời, review invalidation, thứ tự session event, transfer, release và rollback.

## 18. Ánh xạ API

| Operation ID | Method / path | Request schema | Response schema | Auth / permission | Idempotency | Correlation | Khoảng trống contract |
|---|---|---|---|---|---|---|---|
| `<operationId>` | `<METHOD /v1/...>` | `<schema>` | `<schema>` | `<guard>` | `<required>` | `<required>` | `<khoảng trống hoặc không có>` |

Không tự đặt ra endpoint production. Ghi endpoint thiếu hoặc chưa đầy đủ là khoảng trống contract cần công việc contract có đánh phiên bản.

## 19. Sự kiện

| Sự kiện | Bên phát | Bên nhận | Điểm kích hoạt | Schema payload | Thứ tự | Idempotency | Chuyển giao / thử lại |
|---|---|---|---|---|---|---|---|
| `<EventType>` | `<MOD-*>` | `<consumer>` | `<commit point>` | `<schema>` | `<scope>` | `<event_id>` | `<outbox/workflow>` |

## 20. Lỗi và khôi phục

| Mã lỗi | Điểm kích hoạt | Kết quả HTTP / workflow | Thông điệp cho người dùng/người vận hành | Thử lại | Khôi phục | Audit / cảnh báo |
|---|---|---|---|---|---|---|
| `<ERROR_CODE>` | `<điều kiện>` | `<status>` | `<ý định thông điệp>` | `<yes/no>` | `<hành động>` | `<event>` |

## 21. Kiểm toán và nguồn gốc

Nêu rõ actor/service identity, hành động, đối tượng, phiên bản trước/sau, lý do, approval ID, correlation ID, nguồn/provider/model khi áp dụng, checksum, chi phí và retention. Audit phải append-only; việc sửa sai phải tạo thêm bản ghi.

## 22. Dữ liệu vận hành (telemetry)

| Signal | Loại | Chiều dữ liệu | Hạn chế PII | Mục đích SLO / alert | Sampling |
|---|---|---|---|---|---|
| `<signal>` | `<trace/metric/log/business event>` | `<dimensions>` | `<redaction>` | `<mục đích>` | `<policy>` |

Telemetry không được tạo điểm số, chẩn đoán hoặc hồ sơ quảng cáo cho trẻ.

## 23. Yêu cầu phi chức năng

| NFR ID | Thuộc tính | Mục tiêu | Cách xác minh | Mức ưu tiên | Owner / quyết định |
|---|---|---|---|---|---|
| `<NFR-*>` | `<availability/performance/security/privacy/safety/accessibility/recovery/cost>` | `<mục tiêu đo lường được>` | `<test/bằng chứng>` | `<priority>` | `<owner>` |

## 24. Tiêu chí chấp nhận bằng Gherkin

Liệt kê ID và mục đích của các scenario; file `.feature` thực thi được duy trì tại đường dẫn acceptance dự kiến.

### Nhóm scenario bắt buộc

- happy path;
- từ chối authorization và cô lập xuyên ranh giới;
- validation và trạng thái không hợp lệ;
- idempotent retry và replay xung đột;
- concurrency;
- lỗi offline/degraded/provider;
- rollback/compensation;
- safety/privacy/recall khi áp dụng;
- accessibility và recovery;
- bằng chứng audit/telemetry.
- đủ state applicability và chuyển state của từng màn hình;
- đối chiếu render với prototype/component source và manifest;
- Trust Layer/Wonder Layer, perceived trust, child-safety và ethical-conversion;
- human visual approval gate; acceptance kỹ thuật không được tự thay thế phê duyệt trực quan.

```gherkin
@<use-case-id> @<priority>
Scenario: <kết quả nghiệp vụ quan sát được>
  Given <precondition có căn cứ từ nguồn>
  When <hành động actor>
  Then <kết quả có thể kiểm thử>
  And <bằng chứng trạng thái, dữ liệu, event hoặc audit>
```

## 25. Truy vết

| Chiều truy vết | ID / tham chiếu | Trạng thái bao phủ | Ghi chú |
|---|---|---|---|
| Capability | `<CAP-*>` | `<covered/gap>` | |
| Feature | `<FEATURE-ID>` | | |
| Journey | `<J-*>` | | |
| Business rule | `<BR-*>` | | |
| Role / permission | `<R-*; permission>` | | |
| Màn hình / trạng thái | `<F-*; O-*; state machine>` | | |
| Screen Requirement | `<docs/design/...>` | | |
| Prototype / component | `<source path; version>` | | |
| Screen manifest | `<screen-manifest.json>` | | |
| Screenshot / viewport | `<PNG path; WxH>` | | |
| Accessibility / trust review | `<evidence path>` | | |
| Human visual approval | `<reviewer; review evidence; status>` | | |
| API / schema | `<operationId; schema>` | | |
| Event | `<EventType>` | | |
| Dữ liệu | `<entity>` | | |
| Error | `<ERROR_CODE>` | | |
| Test | `<TEST-*; Gherkin scenario>` | | |
| Quyết định / ADR | `<OD-*; ADR-*>` | | |

Với mỗi màn hình, duy trì chuỗi chi tiết không đứt đoạn:

`Use Case -> Business Rule -> Screen -> State -> Prototype/component -> Screenshot PNG -> Acceptance Test -> Codex implementation task -> Human visual approval`.

Không coi screenshot là bằng chứng nếu không truy được về source/version/fixture/token/asset; không coi visual là approved nếu thiếu reviewer con người và biên bản/bằng chứng.

## 26. Quyết định của Product Owner và giả định

### Quyết định của Product Owner

| Decision ID / khoảng trống | Câu hỏi | Tác động | Cổng yêu cầu | Trạng thái |
|---|---|---|---|---|
| `<OD-*>` | `<câu hỏi>` | `<flow/field/policy>` | `<gate>` | `OPEN` |

### Giả định

| Giả định | Lý do | Owner xác minh | Hạn hiệu lực / cổng |
|---|---|---|---|
| `[ASSUMPTION] <nội dung>` | `<lý do>` | `<owner>` | `<cổng>` |

## 27. Phụ thuộc

| Loại | Phụ thuộc | Trạng thái yêu cầu | Ảnh hưởng khi không sẵn sàng |
|---|---|---|---|
| `<requirement/contract/data/decision/provider/release>` | `<ID>` | `<status>` | `<block/fallback>` |

## 28. Định nghĩa Sẵn sàng

- [ ] Capability ID, Feature ID và Use Case ID tồn tại trong các bản đồ chương trình.
- [ ] Actor chính, module owner và permission bắt buộc đã rõ hoặc đã ghi điểm chặn rõ ràng.
- [ ] Đã xác định tham chiếu nguồn và business rule áp dụng.
- [ ] Đã liệt kê Owner Decision đang mở và assumption.
- [ ] Đã ánh xạ phụ thuộc về state, error, API, event và data.
- [ ] Đã phân công đường dẫn acceptance và người rà soát.
- [ ] Không đưa vào hành vi nền tảng bị cấm hoặc phụ thuộc vào ví dụ cụ thể.
- [ ] Nếu có UI, đã đọc Design Standard, Screen Design Deliverable Contract, token và brand asset canonical.
- [ ] Nếu có UI, đã có inventory Screen ID/plane, đủ 20 nội dung, đủ 15 state applicability và các đường dẫn requirement/prototype/manifest/render/acceptance/trace.
- [ ] Human reviewer được xác định hoặc thiếu reviewer đã được ghi blocker; AI Agent không tự điền reviewer hay approval.
- [ ] Nếu không có UI, diagram thay thế và đường dẫn truy vết đã được xác định.

## 29. Định nghĩa Hoàn thành

- [ ] Luồng chính, luồng thay thế và luồng ngoại lệ đầy đủ, nhất quán nội bộ.
- [ ] Authorization tại backend và kiểm thử cô lập âm có thể thực hiện được.
- [ ] State transition, validation, thay đổi dữ liệu và ranh giới transaction được nêu rõ.
- [ ] Đã bao phủ idempotency, concurrency, retry, fallback và rollback.
- [ ] Ánh xạ API/schema/event/error nhận biết phiên bản và ghi rõ khoảng trống.
- [ ] Tiêu chí audit, telemetry, NFR và accessibility đo lường được.
- [ ] Gherkin bao phủ positive path và negative path.
- [ ] Truy vết không có orphan ngầm.
- [ ] Owner Decision giữ nguyên trạng thái chưa xử lý, trừ khi bản ghi có thẩm quyền là `APPROVED`.
- [ ] Đã hoàn thành các bước rà soát bắt buộc mà không để AI tự phê duyệt hoặc publish.
- [ ] Mỗi màn hình có đủ 20 nội dung bắt buộc và phần `## EMOTIONAL AND TRUST DESIGN` riêng.
- [ ] Mỗi màn hình đánh giá đủ 15 state; mọi `NOT APPLICABLE` có lý do kiểm chứng được.
- [ ] Prototype/component chạy được dùng fixture xác định; screenshot được render từ đúng source và nhúng vào requirement, hoặc blocker tooling khiến visual chưa được coi là `DONE`.
- [ ] `screen-manifest.json`, token version, logo asset, viewport và tên file render được truy vết.
- [ ] Accessibility, trust, child-safety và ethical-conversion review có bằng chứng.
- [ ] Human visual approval được ghi bởi người duyệt thật; AI Agent không tự ghi `APPROVED` hoặc tạo baseline/golden.

## 30. Lịch sử thay đổi

| Phiên bản | Ngày | Thay đổi | Người biên soạn / người phê duyệt | Quyết định / ADR |
|---|---|---|---|---|
| `<version>` | `<date>` | `<thay đổi>` | `<role>` | `<tham chiếu>` |
