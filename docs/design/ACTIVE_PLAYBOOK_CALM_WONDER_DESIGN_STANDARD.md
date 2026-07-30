# Active Playbook Calm Wonder — Chuẩn thiết kế UI/UX chính thức

## 1. Trải nghiệm thương hiệu

**Calm Wonder — Tin cậy trước, kỳ diệu sau**

- Bề mặt dành cho phụ huynh/operator sử dụng **Trust Layer**: rõ ràng, bình tĩnh, minh bạch và chính xác.
- Bề mặt Child Play sử dụng **Wonder Layer**: lựa chọn, năng lực, kết nối và niềm vui có tiết chế.
- Tỷ trọng cảm xúc: **70% bình tĩnh + 20% rõ ràng + 8% tò mò + 2% kỳ diệu**.
- Giao diện không được trông như một ứng dụng trẻ em rẻ tiền hoặc lạm dụng màu sắc.
- Hiệu ứng “wow” chỉ được tập trung tại những khoảnh khắc có ý nghĩa: Card Portal, Object Alive và Journey Constellation.

## 2. Hệ thống logo

Các asset được cung cấp:

- `design/brand/active-playbook-mark.png`;
- `design/brand/active-playbook-lockup-horizontal.png`;
- `design/brand/active-playbook-lockup-vertical.png`.

Cách sử dụng:

- Mark: app icon, compact navigation, scan frame signature và khoảnh khắc thương hiệu nhỏ.
- Horizontal lockup: website header, product page, checkout và bề mặt trust/legal.
- Vertical lockup: splash, màn onboarding đầu tiên và packaging presentation.
- Dùng nguyên asset được cung cấp; không tạo lại bằng chữ hoặc generative AI.
- Không kéo giãn, xoay, cắt, đổi màu, thêm hiệu ứng hoặc tách các thành phần của mark.
- Clear space tối thiểu bằng đường kính chấm tròn màu cam quanh toàn bộ logo.
- Kích thước hiển thị tối thiểu: mark 24 logical px; horizontal lockup 120 logical px.
- Các file hiện tại là raster trên nền trắng. Chỉ dùng trên bề mặt trắng/sáng. Bản transparent/vector và inverse phải được phê duyệt trước khi dùng production trên nền màu hoặc nền tối.

Trạng thái asset canonical vẫn là `PROVISIONAL_RASTER_MASTERS`; việc tích hợp tài liệu không đồng nghĩa phê duyệt production master.

## 3. Canonical color tokens

### Neutral foundation

- Horizon Canvas `#F4F7FB`.
- Warm Canvas `#FFF9F3`.
- Surface `#FFFFFF`.
- Horizon Ink `#081A36`.
- Ink Soft `#52637B`.
- Border `#DDE5F0`.
- Horizon Night `#06142D`.

### Brand accents

- Active Navy `#01235E`.
- Active Teal `#01AAA6`.
- Active Coral `#FD5149`.
- Active Orange `#FDA504`.
- Active Blue `#018BFD`.
- Active Purple `#896BFC`.

### Tỷ trọng sử dụng

- 65–70% neutral canvas, surface và khoảng trắng.
- 18–22% navy.
- 6–8% teal hoặc blue.
- Tổng coral, orange và purple ở mức 3–5%.

Quy tắc:

- Coral không phải màu lỗi mặc định và không được tạo cảm giác xấu hổ.
- Orange/coral không được tạo khẩn cấp giả.
- Màu sắc không bao giờ là phương tiện duy nhất truyền đạt ý nghĩa.
- Không lấy mẫu pixel anti-aliased của logo để tạo UI token; dùng các giá trị canonical ở trên.

## 4. Typography

- UI family chính: **Be Vietnam Pro Variable**.
- Không commit hoặc phân phối lại font file **chưa được Owner duyệt**.
- Font binary được duyệt chỉ được vendored dưới dạng build asset bất biến khi
  có nguồn chính thức được ghim, license đi kèm, SHA-256, dependency/cost
  register và phạm vi sử dụng repository rõ ràng.
- Không tải font lúc runtime. Dùng package, build asset hoặc system
  configuration có giấy phép phù hợp với sản phẩm.
- Body: 16–18 px.
- Label: 14–16 px.
- Không dùng quá bốn font weight trên một màn hình.
- Không đặt nội dung quan trọng bên trong ảnh raster.
- Tránh viết hoa không cần thiết.

### 4.1. Ngôn ngữ dành cho người dùng — bắt buộc

Microcopy phải được viết từ góc nhìn của người dùng, không phải từ cấu trúc code hoặc quy trình vận hành.

- Phạm vi kiểm tra gồm text nhìn thấy, CTA, label, placeholder, helper text, lỗi, toast, dialog, tooltip, `aria-label`, alt text và screen-reader announcement.
- Mỗi thông báo phải giúp người dùng hiểu: điều gì vừa xảy ra; họ có thể làm gì tiếp theo; dữ liệu, quyền hoặc lần đăng nhập đã thay đổi hay chưa.
- Không hiển thị từ nội bộ: `section`, `state`, `actor`, `fixture`, `token`, `Screen ID`, `backend`, `frontend`, `API`, `payload`, `telemetry`, `session`, `recovery`, `fallback`, `challenge`, `factor`, `registry`, `policy`, `scope`, `role`, state ID, Owner Decision marker hoặc ID truy vết.
- Không hiển thị marker như `[OWNER DECISION REQUIRED]`, `PROVISIONAL_PENDING_*`, mã `OD-*`, `ODG-*`, `BR-*`, `API-*`, `EVT-*` hoặc role code `R-*`.
- Thuật ngữ kỹ thuật vẫn được dùng trong Requirement, manifest, traceability, CSS class, test selector và code identifier, nhưng không được đi vào text node hoặc accessibility name.
- Thuật ngữ sản phẩm/nền tảng không có từ thay thế chính xác, ví dụ Passkey, chỉ được dùng khi Requirement cho phép; lần xuất hiện đầu phải giải thích bằng tiếng Việt ngắn gọn, ví dụ “khóa truy cập (Passkey)”.
- Khi có cách nói dễ hiểu hơn, dùng: “không có kết nối mạng” thay “offline/ngoại tuyến”; “đăng nhập lại” thay “session expired”; “cách khác để tiếp tục” thay “fallback/recovery”; “quyền của bạn” thay role; “những hồ sơ bạn được xem” thay scope; “mã xác minh” thay OTP trong câu hướng dẫn.
- Prototype chưa có thiết kế riêng phải hiển thị trạng thái nội bộ `NOT_READY_FOR_VISUAL_REVIEW` ngoài bằng chứng review và fail closed trên bề mặt xem; không được đưa metadata tổng quát lên UI để lấp chỗ trống.
- Trước render, review copy phải kiểm tra cả DOM text và accessibility text. Có thuật ngữ bị cấm là lỗi chặn render và human visual review.

## 5. Shape và spacing

- Primary card: radius 24–28.
- Learning Stage: radius 32–36.
- Button: radius 14–16.
- Input: radius 14–16.
- Mobile horizontal margin: 20.
- Large section gap: 28–36.
- Card padding: 16–24.
- CTA explanation gap: 12–16.
- Touch target mặc định: tối thiểu 44×44; mục tiêu nội bộ là 48×48 khi có thể.

Tạo và tái sử dụng **AP Opening Shape** cho scan frame, hero, Learning Stage và Card Portal. Không áp dụng shape này cho mọi card nhỏ.

### 5.1. Adaptive window layout

- Thiết kế theo cửa sổ khả dụng, không theo tên thiết bị hoặc orientation:
  compact `<600`, medium `600–839`, expanded `840–1199`, large `>=1200`
  logical pixel.
- Background, gradient và ambient decoration thuộc viewport shell và phải phủ
  toàn bộ safe viewport. Max-width chỉ áp dụng cho content rail, vùng đọc, form,
  status và CTA; không tạo “màn điện thoại” có màu riêng đặt giữa tablet.
- Outer padding chuẩn lần lượt là `20`, `32`, `48`, `64` theo bốn lớp trên.
  Content rail tối đa `1120`, Trust content rail tối đa `960`, readable/action
  rail tối đa `520`.
- Header dùng cùng adaptive rail với nội dung và phải wrap/reflow khi thiếu chỗ
  hoặc text scale tăng. Không chốt nhãn vào tọa độ viewport.
- Cửa sổ thấp có thể đổi từ stacked sang side-by-side theo width + height
  constraint; giữ nguyên reading/focus/semantic order và có scroll fallback.
- Visual review phải gồm cạnh breakpoint, tablet dọc, cửa sổ rộng nhưng thấp,
  large text và bốn mép/corner để chặn overflow, seam, gutter hoặc pillarbox.

## 6. Hình ảnh

Phong cách: **Soft Physical Reality**

- Tỷ lệ tương đối chính xác.
- Chất liệu giấy mờ, gỗ sơn, cao su mềm hoặc polymer.
- Ánh sáng studio ấm và bóng đổ mềm.
- Nền tối giản.
- Đủ khả năng nhận biết để hỗ trợ học tập.
- Không biến mọi động vật thành nhân vật hoạt hình.
- Không dùng ảnh sản phẩm giả hoặc packaging mockup gây hiểu nhầm.

## 7. Bề mặt phụ huynh và trẻ

### Parent/Operator — Trust Layer

- Chủ yếu dùng canvas, surface và navy.
- Teal/blue là functional accent.
- Hiển thị rõ giá, gia hạn, hủy, camera/data, thiết bị và quyền sở hữu.
- Không mascot quá mức, security badge giả hoặc áp lực gamification.
- Mọi hành động nhạy cảm phải hiển thị trạng thái, hậu quả, cách phục hồi và khả năng audit.

### Child Play — Wonder Layer

- Không hiển thị giá, premium banner, account security, renewal hoặc shopping.
- Một hành động chính.
- Cho phép lựa chọn trong 2–3 phương án phù hợp.
- Không streak guilt, leaderboard, loss framing hoặc phản hồi phạt bằng màu đỏ.
- Không infinite feed.
- `SCREEN_HANDOFF` và điểm dừng tự nhiên là bắt buộc.

## 8. Signature moments

1. **Card Portal**: thẻ vật lý được scan mở vào không gian học tập số.
2. **Object Alive**: đối tượng phản hồi nhẹ nhàng và có ý nghĩa.
3. **Journey Constellation**: các thẻ đã hoàn tất tạo thành bản đồ tri thức bình tĩnh.

Các khoảnh khắc này phải có phương án `REDUCED_MOTION`.

## 9. Motion

- Press: 90–120 ms.
- Micro interaction: 160–220 ms.
- Component change: 240–320 ms.
- Page transition: 320–400 ms.
- Card Portal: 650–850 ms.
- Không dùng motion không có mục đích.
- Không dùng infinite motion loop.
- Không chặn interaction trong khi decorative motion hoàn tất.
- Luôn hỗ trợ Reduce Motion.

## 10. Accessibility và trust

- Mục tiêu contrast cho normal text: 4.5:1.
- Mục tiêu contrast cho large text: 3:1.
- Focus phải nhìn thấy được.
- Hỗ trợ text scaling.
- Có screen-reader label.
- Có caption/transcript cho audio có ý nghĩa.
- Có reduced motion.
- Error description phải nêu điều gì đã xảy ra và cách phục hồi.
- Permission được yêu cầu đúng thời điểm, không yêu cầu toàn bộ ở lần mở đầu tiên.
- Parent gate bắt buộc với commerce, account, privacy và security action.

## 11. Pattern bị cấm

- Vẽ lại logo hoặc typeset logo bằng font.
- Màu thương hiệu không nhất quán.
- Review giả, scarcity giả hoặc security badge giả.
- Che giấu giá, gia hạn hoặc cách hủy.
- Ảnh AI có đối tượng hoặc anatomy sai.
- Thông báo “Đã xảy ra lỗi” nhưng không có cách phục hồi.
- Quảng cáo trên bề mặt dành cho trẻ.
- Guilt notification, streak pressure hoặc leaderboard.
- Infinite feed, autoplay hoặc audio không được kiểm soát.
- Upsell hướng tới trẻ.
- Thiết kế bỏ qua loading, error, offline hoặc permission state.
- Đưa thuật ngữ code/vận hành, ID nội bộ, state ID, fixture hoặc Owner Decision marker lên bề mặt người dùng.
- Dùng màn metadata/wireframe chung làm visual review candidate cho một màn chưa có renderer riêng.

## 12. Quy tắc bằng chứng và phê duyệt

- Runnable prototype/component là nguồn của screenshot; ảnh UI độc lập không phải source of truth.
- Fixture phải xác định, tổng hợp và không chứa dữ liệu production.
- Mỗi state áp dụng phải có requirement, render và traceability; mỗi state không áp dụng phải có lý do.
- Mỗi render phải vượt user-facing language gate; ảnh có copy kỹ thuật hoặc nội bộ không đủ điều kiện review.
- AI Agent không được tự đánh dấu visual `APPROVED` hoặc tự tạo human visual approval.
- Visual regression baseline chỉ được tạo hoặc thay thế sau human review có bằng chứng.
