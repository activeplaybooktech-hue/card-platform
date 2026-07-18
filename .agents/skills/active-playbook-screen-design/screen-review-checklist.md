# Checklist review màn hình

## 1. Functional Requirement

- [ ] Screen khớp Use Case và Business Rules đã được phê duyệt.
- [ ] Đủ 20 nội dung trong `docs/design/SCREEN_REQUIREMENT_TEMPLATE.md`.
- [ ] Actor, entry, exit, primary CTA và secondary actions được xác định.
- [ ] Mọi hành động nhạy cảm có authorization thực thi ở backend.
- [ ] Data read/write, transaction, idempotency và concurrency được mô tả nếu áp dụng.
- [ ] Error Catalogue, audit và telemetry được ánh xạ.
- [ ] Quyết định chưa chốt được ghi `[OWNER DECISION REQUIRED]`; giả định tạm thời ghi `[ASSUMPTION]`.

## 2. State coverage

Requirement và manifest phải có đủ đúng 15 state, mỗi state là `APPLICABLE` hoặc `NOT APPLICABLE` và có lý do:

- [ ] `DEFAULT`
- [ ] `LOADING`
- [ ] `EMPTY`
- [ ] `SUCCESS`
- [ ] `ERROR_RECOVERABLE`
- [ ] `ERROR_BLOCKING`
- [ ] `OFFLINE`
- [ ] `PERMISSION_REQUIRED`
- [ ] `PERMISSION_DENIED`
- [ ] `SESSION_EXPIRED`
- [ ] `READ_ONLY`
- [ ] `CONFIRMATION`
- [ ] `DESTRUCTIVE_CONFIRMATION`
- [ ] `REDUCED_MOTION`
- [ ] `LARGE_TEXT`

- [ ] Mỗi state áp dụng có trigger, content/feedback, action và recovery/safe exit.
- [ ] State `NOT APPLICABLE` không có prototype hoặc screenshot giả.
- [ ] Offline không ngụ ý lệnh ghi/auth/revoke đã hoàn tất nếu không có contract.

## 3. Brand và layer

- [ ] Dùng đúng logo asset đã cung cấp; không tạo lại hoặc đổi màu.
- [ ] Raster logo hiện tại chỉ xuất hiện trên nền trắng/sáng.
- [ ] Nhu cầu SVG, transparent hoặc inverse được ghi `[OWNER DECISION REQUIRED]`.
- [ ] Dùng token canonical và ghi token version.
- [ ] Trust Layer hoặc Wonder Layer được gắn nhãn và áp dụng đúng.
- [ ] Calm Wonder density được giữ: tin cậy trước, kỳ diệu sau.

## 4. UX, trust và ethics

- [ ] Có một primary action rõ ràng và cognitive-load budget được mô tả.
- [ ] Người dùng có thể quay lại, hủy, bỏ qua hoặc dừng mà không bị trừng phạt.
- [ ] Không autoplay, infinite feed, dark pattern hoặc urgency giả.
- [ ] Giá, gia hạn và hủy rõ ràng nếu áp dụng.
- [ ] Camera/data/ownership/device explanation khớp kiến trúc thật.
- [ ] Không có fake review, scarcity, trust badge, security badge hoặc privacy claim.
- [ ] Ethical-conversion review hoàn tất nếu liên quan Commerce.

## 4.1. Ngôn ngữ dành cho người dùng

- [ ] Visible text, CTA, label, placeholder, helper, error, toast và dialog dùng ngôn ngữ đời thường phù hợp actor.
- [ ] `aria-label`, alt text, tooltip và screen-reader announcement cũng vượt cùng copy gate.
- [ ] Không có `section`, `state`, `actor`, `fixture`, `token`, `Screen ID`, `backend`, `frontend`, `API`, `payload`, `telemetry`, `session`, `recovery`, `fallback`, `challenge`, `factor`, `registry`, `policy`, `scope`, `role`, state ID hoặc ID truy vết trên UI.
- [ ] Không có `[OWNER DECISION REQUIRED]`, `PROVISIONAL_PENDING_*`, mã OD/ODG/BR/API/EVT hoặc role code trên UI.
- [ ] Thuật ngữ sản phẩm bắt buộc được giải thích bằng tiếng Việt ở lần xuất hiện đầu.
- [ ] Mỗi thông báo cho biết điều xảy ra, bước tiếp theo và tác động thật.
- [ ] Screen chưa có renderer riêng fail closed; generic metadata/wireframe không được dùng làm review candidate.

## 5. Child safety

- [ ] Không commerce, quảng cáo, paywall, guilt pressure, streak hoặc leaderboard hướng tới trẻ.
- [ ] Không có trạng thái “sai”, score, ranking hoặc phản hồi gây xấu hổ.
- [ ] Parent gate được áp dụng cho Commerce, account, privacy và security nếu cần.
- [ ] Play Mode có `SCREEN_HANDOFF` và điểm dừng tự nhiên.
- [ ] Không có runtime generative AI/media trong phiên chơi của trẻ.

## 6. Accessibility

- [ ] Contrast đạt tiêu chí.
- [ ] Focus visible và thứ tự focus đúng.
- [ ] Screen-reader semantics đầy đủ.
- [ ] Touch target đạt tối thiểu `44×44`, ưu tiên `48×48`.
- [ ] `LARGE_TEXT` không cắt/che nội dung.
- [ ] `REDUCED_MOTION` giữ nguyên khả năng hiểu và thao tác.
- [ ] Caption/transcript có đủ nếu áp dụng.
- [ ] Không dùng màu làm tín hiệu duy nhất.

## 7. Visual evidence và manifest

- [ ] Prototype/component chạy được và dùng deterministic fixture.
- [ ] Screenshot PNG được render từ chính source, không phụ thuộc mạng.
- [ ] Viewport và tên file đúng hợp đồng.
- [ ] Requirement nhúng/link mọi render của state/viewport áp dụng.
- [ ] Không có đường dẫn, file ảnh hoặc trạng thái render giả.
- [ ] `screen-manifest.json` hợp lệ theo schema trong `.agents/skills`.
- [ ] Screen ID authority ghi rõ; schema compatibility không được coi là giải quyết `ODG-009`.
- [ ] Accessibility, trust, child-safety và ethical-conversion review evidence được ghi trung thực.
- [ ] User-facing language gate có kết quả và không còn blocker copy.

## 8. Traceability

- [ ] Có chuỗi đầy đủ:
  `Use Case → Business Rule → Screen → State → Prototype → Screenshot → Acceptance Test → Codex implementation task`.
- [ ] Mỗi state có ít nhất một traceability row, kể cả khi `NOT APPLICABLE`.
- [ ] Mọi ID/path tồn tại hoặc có blocker rõ ràng.

## 9. Human approval gate

- [ ] Human reviewer được chỉ định bằng danh tính thật, không do Codex suy diễn.
- [ ] `APPROVED` có reviewer thật, thời điểm review, evidence và approved baseline files; không trường nào dùng khoảng trắng, `UNASSIGNED`, `[PENDING]` hoặc placeholder tương đương.
- [ ] Screenshot được render không tự động trở thành visual baseline.
- [ ] Codex/AI Agent không tự approve visual, không tự tạo reviewer hoặc review evidence.
