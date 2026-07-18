# <SCREEN_ID> — <SCREEN_NAME>

> Template này bắt buộc cho mọi Functional Requirement có giao diện. Không xóa mục; nội dung chưa chốt phải ghi `[OWNER DECISION REQUIRED]`, giả định tạm thời phải ghi `[ASSUMPTION]`, artefact chưa tồn tại phải ghi trạng thái/blocker thật.

## 1. SCREEN ID VÀ METADATA

- Screen ID: `<SCREEN_ID>`
- Screen name:
- Screen ID authority: `PROVISIONAL_PENDING_ODG_009 | CANONICAL_APPROVED`
- Feature ID:
- Use Case ID:
- Module:
- Plane: `PARENT | CHILD_PLAY | OPERATOR | COMMERCE | PUBLIC_WEB`
- Layer: `TRUST | WONDER`
- Status: `DRAFT`
- Requirement owner:
- Human visual reviewer: `UNASSIGNED`
- Token version:
- Brand asset version:
- Screen manifest:
- Owner Decisions:
- Blockers:

Việc schema chấp nhận ID `F-*`, `FA-*` hoặc `SCREEN-*` không xác lập catalogue nào là canonical. Giữ `PROVISIONAL_PENDING_ODG_009` cho đến khi authority được chốt.

## 2. SCREEN PURPOSE

- Mục tiêu nghiệp vụ:
- Mục tiêu người dùng:
- Ngoài phạm vi:
- Kết quả đo được:

## 3. ACTOR

- Actor chính:
- Actor phụ:
- Trạng thái xác thực:
- Household/role scope:
- Parent gate nếu áp dụng:
- Actor không được phép:

## 4. ENTRY POINT

| Entry point | Trigger | Điều kiện | Source screen/state | Deep link/route |
|---|---|---|---|---|
| | | | | |

## 5. EXIT POINT

- Success exit:
- Cancel/back exit:
- Safe stop:
- Session-expiry exit:
- Blocking-error exit:
- Dữ liệu phải bảo toàn khi thoát:

## 6. PRIMARY CTA

- Label tiếng Việt:
- Mục tiêu:
- Điều kiện enable/disable:
- Backend command hoặc navigation:
- Idempotency/correlation nếu là command:
- Phản hồi sau thao tác:

### User-facing language gate

- Copy audience và mức độ hiểu dự kiến:
- Thuật ngữ sản phẩm bắt buộc cần giải thích:
- Cách gọi đời thường được chọn:
- Kết quả quét visible text:
- Kết quả quét `aria-label`/alt/placeholder/screen-reader text:
- Blocker copy hoặc Owner Decision:

Không đưa `section`, `state`, `actor`, `fixture`, `token`, `Screen ID`, `backend`, `frontend`, `API`, `payload`, `telemetry`, `session`, `recovery`, `fallback`, `challenge`, `factor`, `registry`, `policy`, `scope`, `role`, state ID, Owner Decision marker hoặc ID truy vết lên UI. Thuật ngữ kỹ thuật vẫn được phép trong các phần metadata của Requirement này.

## 7. SECONDARY ACTIONS

| Action | Actor/permission | Điều kiện | Kết quả | Có thể hủy/quay lại? |
|---|---|---|---|---|
| | | | | |

## 8. BACKEND AUTHORIZATION

- Backend enforcement point:
- Permission/role/policy:
- Resource scope:
- Ownership/entitlement check:
- Recent-auth/step-up requirement:
- Denial behavior:
- Audit requirement:

Không dùng việc ẩn/disable control ở frontend thay cho authorization phía backend.

## 9. DATA READ/WRITE

| Data/entity | READ/WRITE | Fields tối thiểu | Source/API | Transaction boundary | Offline/cache | Privacy/retention |
|---|---|---|---|---|---|---|
| | | | | | | |

- Không sử dụng production data trong prototype/render.
- Không lưu camera frame mặc định.

## 10. BUSINESS RULES

| Business Rule ID | Nội dung áp dụng | Cách thể hiện trên UI | State liên quan | Owner Decision |
|---|---|---|---|---|
| | | | | |

## 11. ERROR MAPPING

| Error ID/code | Trigger | State hiển thị | Microcopy tiếng Việt | Recovery | Telemetry/audit |
|---|---|---|---|---|---|
| | | | | | |

Không dùng thông báo chung chung không nêu điều đã xảy ra và cách phục hồi.

## 12. TELEMETRY

| Event | Trigger | Thuộc tính cho phép | Dữ liệu bị cấm | Correlation | Success/failure signal |
|---|---|---|---|---|---|
| | | | | | |

- Analytics consent/opt-in:
- Không ghi secret, raw child data, camera frame hoặc PII không cần thiết vào log/telemetry.

## 13. RESPONSIVE RULES

- Primary viewport:
- Compact viewport:
- Large-phone viewport:
- Tablet behavior:
- Web/Operator behavior:
- Mobile horizontal margin:
- Max content width:
- Scroll behavior:
- Safe areas/keyboard:
- Orientation:
- Large-text reflow:
- Touch target: tối thiểu `44×44`, ưu tiên `48×48` logical px.

Viewport chuẩn: mobile `390×844`, `360×800`, `430×932`; tablet `1024×1366`; web/operator `1440×1024`, `1280×800`.

## 14. COMPONENT INVENTORY

| Component | Vai trò | Token/component source | States | Accessibility | Authorization/data dependency |
|---|---|---|---|---|---|
| | | | | | |

### Brand application

- Logo variant:
- Logo placement và clear space:
- Background: chỉ dùng raster logo hiện tại trên nền trắng/sáng.
- Color distribution:
- AP Opening Shape usage:
- Imagery style:
- Nếu cần SVG, transparent hoặc inverse logo: `[OWNER DECISION REQUIRED]`.

## 15. STATE MATRIX

Mỗi dòng phải dùng đúng `APPLICABLE` hoặc `NOT APPLICABLE` và có lý do. `NOT APPLICABLE` không phải lý do để xóa state. Không ghi prototype/screenshot chưa tồn tại.

| State ID | Applicability | Lý do | Trigger | Nội dung/feedback | Primary action | Recovery/exit | Auth/data effect | Prototype | Screenshot |
|---|---|---|---|---|---|---|---|---|---|
| DEFAULT | | | | | | | | | |
| LOADING | | | | | | | | | |
| EMPTY | | | | | | | | | |
| SUCCESS | | | | | | | | | |
| ERROR_RECOVERABLE | | | | | | | | | |
| ERROR_BLOCKING | | | | | | | | | |
| OFFLINE | | | | | | | | | |
| PERMISSION_REQUIRED | | | | | | | | | |
| PERMISSION_DENIED | | | | | | | | | |
| SESSION_EXPIRED | | | | | | | | | |
| READ_ONLY | | | | | | | | | |
| CONFIRMATION | | | | | | | | | |
| DESTRUCTIVE_CONFIRMATION | | | | | | | | | |
| REDUCED_MOTION | | | | | | | | | |
| LARGE_TEXT | | | | | | | | | |

## EMOTIONAL AND TRUST DESIGN

<!-- Nội dung bắt buộc số 16. Giữ nguyên heading này. -->

### Desired emotional state

Người dùng cần cảm thấy gì khi vào màn hình?

### Primary perceived risk

Người dùng có thể lo lắng điều gì?

### Trust evidence

Màn hình cung cấp bằng chứng hoặc sự minh bạch nào? Chỉ ghi claim đã được xác minh; không tự tạo trust badge, review hoặc privacy claim.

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

Có cần khoảnh khắc kỳ diệu không? Nếu có, nó phục vụ mục tiêu gì? Wonder không được gây phân tán hoặc chặn tương tác.

### Ethical conversion

Nếu liên quan mua hàng, giá, chu kỳ, ngày gia hạn, tự động gia hạn, cách hủy và hậu quả sau hủy đã rõ chưa? Có dark pattern, urgency giả hoặc scarcity giả không?

### Child safety

- Có dữ liệu trẻ không?
- Có parent gate không?
- Có quảng cáo, paywall hoặc thương mại hướng tới trẻ không?
- Có autoplay, infinite feed, streak pressure, leaderboard hoặc phản hồi gây xấu hổ không?
- Nếu là Play Mode, `SCREEN_HANDOFF` và điểm dừng tự nhiên nằm ở đâu?

### Exit feeling

Người dùng cần cảm thấy gì khi rời màn hình?

## 17. VISUAL DESIGN EVIDENCE

Không tạo tên file hoặc link ảnh giả. Với mỗi state áp dụng và viewport cần giao, thêm một dòng:

| Screen/State | Viewport | Requirement | Prototype source | Render method | PNG render | Token version | Logo asset | Manifest | Visual status |
|---|---|---|---|---|---|---|---|---|---|
| | | | `NOT_STARTED` | `PLAYWRIGHT_PENDING_TOOLING` | `BLOCKED_TOOLING` | | | | `NOT_STARTED` |

- Source phải chạy được và dùng deterministic fixture.
- BA prototype không thay thế implementation render trước Definition of Done.
- Ảnh AI độc lập chỉ có thể là `CONCEPT_ONLY`, không dùng để nghiệm thu.

## 18. ACCESSIBILITY ACCEPTANCE

- [ ] Contrast text thường đạt mục tiêu `4.5:1`; text lớn đạt `3:1`.
- [ ] Focus visible và thứ tự focus hợp lý.
- [ ] Có screen-reader label/name/role/value phù hợp.
- [ ] Touch target tối thiểu `44×44`, ưu tiên `48×48`.
- [ ] `LARGE_TEXT` không cắt, che hoặc mất hành động.
- [ ] `REDUCED_MOTION` loại bỏ chuyển động không cần thiết.
- [ ] Audio/video có caption/transcript nếu áp dụng.
- [ ] Không dùng màu làm tín hiệu duy nhất.
- [ ] Error, offline và permission có giải thích/phục hồi.
- [ ] Kiểm tra keyboard/switch control nếu áp dụng.
- [ ] Visible text và accessibility text dùng ngôn ngữ người dùng; không chứa thuật ngữ code/vận hành hoặc ID nội bộ.
- [ ] Mỗi lỗi/trạng thái giúp người dùng hiểu điều xảy ra, việc cần làm và tác động thật.

## 19. HUMAN VISUAL APPROVAL

- Approval authority: `HUMAN_ONLY`
- Status: `NOT_REQUESTED | PENDING | APPROVED | REJECTED`
- Human reviewer: `UNASSIGNED`
- Reviewed at:
- Review record/evidence:
- Approved visual baseline files:
- Review comments:

Codex/AI Agent không được tự chuyển trạng thái sang `APPROVED`, tự điền reviewer hoặc tự tạo review evidence. Screenshot được render thành công không đồng nghĩa với visual approval. Khi `APPROVED`, reviewer, thời điểm, evidence và baseline file phải là dữ liệu thực; khoảng trắng, `UNASSIGNED`, `[PENDING]` hoặc placeholder tương đương không hợp lệ.

## 20. TRACEABILITY

Mỗi state phải truy vết được theo chuỗi:

`Use Case → Business Rule → Screen → State → Prototype → Screenshot → Acceptance Test → Codex implementation task`

| Use Case ID | Business Rule ID | Screen ID | State ID | Prototype | Screenshot | Acceptance Test/Gherkin | Codex implementation task | Status/blocker |
|---|---|---|---|---|---|---|---|---|
| | | | | | | | | |

### Screen-level acceptance

```gherkin
Scenario: <mô tả hành vi có thể kiểm thử>
  Given <tiền điều kiện và actor>
  When <trigger/action>
  Then <kết quả chức năng và state quan sát được>
  And <authorization, audit hoặc telemetry có thể xác minh>
```

### Definition of Ready

- [ ] Use Case, Business Rules, Permission, Error và Owner Decision liên quan đã được ánh xạ.
- [ ] Đủ 15 state với applicability và lý do.
- [ ] Không còn quyết định sản phẩm bị Codex tự suy diễn.
- [ ] Prototype/render task, fixture và reviewer đã được nhận diện.
- [ ] User-facing copy đã được tách khỏi metadata kỹ thuật; thuật ngữ sản phẩm bắt buộc có cách giải thích.

### Definition of Done

- [ ] Requirement và manifest hợp lệ.
- [ ] Mọi state áp dụng có source, render, acceptance và traceability theo hợp đồng.
- [ ] Accessibility, trust, child-safety và ethical-conversion review hoàn tất.
- [ ] Human reviewer đã phê duyệt visual baseline.
- [ ] Codex không tự approve visual.
- [ ] User-facing language gate đạt cho visible text và accessibility text.
