# Mẫu Yêu cầu Chức năng

> Mẫu này dành cho requirement chi tiết của một Use Case trong tương lai. Thay mọi placeholder bằng nội dung có căn cứ từ nguồn. Không được xóa mục; chỉ dùng `Không áp dụng - <lý do>` khi có giải trình. Đánh dấu hành vi chưa được quyết định bằng `[OWNER DECISION REQUIRED]` và giả thuyết tạm thời bằng `[ASSUMPTION]`.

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

## 12. Màn hình và trạng thái UI

| Screen ID | Trạng thái | Điều kiện vào | Hành động khả dụng | Hành động bị vô hiệu hóa/ẩn | Điểm thoát |
|---|---|---|---|---|---|
| `<F-*/O-*>` | `<trạng thái>` | `<điều kiện>` | `<hành động>` | `<hạn chế bảo mật>` | `<trạng thái tiếp theo>` |

Khi áp dụng, phải bao gồm các trạng thái loading, empty, offline, permission denied, conflict, recalled, degraded, success và recovery. Luồng chơi phải duy trì nguyên tắc không autoplay và trạng thái `SCREEN_HANDOFF` bắt buộc.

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
| API / schema | `<operationId; schema>` | | |
| Event | `<EventType>` | | |
| Dữ liệu | `<entity>` | | |
| Error | `<ERROR_CODE>` | | |
| Test | `<TEST-*; Gherkin scenario>` | | |
| Quyết định / ADR | `<OD-*; ADR-*>` | | |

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

## 30. Lịch sử thay đổi

| Phiên bản | Ngày | Thay đổi | Người biên soạn / người phê duyệt | Quyết định / ADR |
|---|---|---|---|---|
| `<version>` | `<date>` | `<thay đổi>` | `<role>` | `<tham chiếu>` |
