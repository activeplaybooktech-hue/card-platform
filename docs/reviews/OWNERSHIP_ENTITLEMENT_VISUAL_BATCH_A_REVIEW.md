# Ownership & Entitlement — Visual Batch A Review

## Kết luận

Rendered review candidates đạt hướng **modern mobile / Trust Layer** và cố ý dùng composition khác nhau theo flow. Trạng thái tổng thể vẫn **PENDING HUMAN VISUAL APPROVAL**; Codex không approve.

## Evidence

- 8 canonical screens; 14 flow moments; 15-state inventory cho từng screen.
- 59 screen-state scenarios × 4 viewport = **236 PNG** render từ Flutter harness.
- Mỗi PNG được render bằng một artboard/process riêng để không mất header, logo hoặc control do dùng chung canvas.
- Không có static HTML; visual harness không sửa production app, migration hoặc RLS. OpenAPI 1.2 là versioned candidate riêng.
- Không dùng production data, secret thật, claimant identity, giá hoặc security badge.

## Layout correction audit — 2026-07-19

| Phát hiện | Sửa tại nguồn | Kết quả evidence |
|---|---|---|
| `F-020/LARGE_TEXT/360×800` có dải chẩn đoán đỏ-vàng do title region thiếu chiều cao | Tăng vùng title và co illustration theo chiều rộng container | PASS — không còn `RenderFlex overflow`, không cắt chữ |
| `F-019/PERMISSION_REQUIRED` và `PERMISSION_DENIED` có sheet che một phần hướng dẫn scanner | Ẩn instruction phía sau khi permission sheet hiện | PASS — thông điệp và hai đường tiếp tục đều đọc trọn vẹn |
| Illustration của Manual Entry/Pack Recalled áp sát cột title | Thêm khoảng cách chữ–hình và scale compact theo container | PASS — tách lớp rõ tại 360×800 và LARGE_TEXT |
| Full coral border làm error card giống vạch lỗi kỹ thuật | Chuyển nền/viền sang neutral hoặc amber; giữ icon và copy làm tín hiệu | PASS — trạng thái vẫn rõ, không phụ thuộc riêng vào màu |
| Multi-artboard renderer đôi lúc bỏ header/logo | Chuyển sang deterministic single-artboard rendering | PASS — đủ header/control/logo trên review candidates |

Visual audit kiểm tra đủ 236 PNG: không phát hiện pure debug-red pixel, nội dung chạm đáy canvas, logo bị thiếu hoặc control Trợ giúp bị mất. Nền gradient chạm mép viewport là background chủ ý, không phải lỗi spacing.

## Composition review

| Flow | Composition | Kết quả |
|---|---|---|
| Activation Intro | Illustrated three-step journey | PASS — không giống form/scanner/error layout |
| Scan Private Secret | Dark camera portal | PASS — camera task nổi bật, manual fallback rõ |
| Public Card ID | Two-code education cards | PASS — giải thích, không cấp quyền |
| Camera Permission | Just-in-time preview/sheet | PASS — có đường nhập tay |
| Manual Entry | Form-first | PASS — không secret fixture |
| Verifying | Progress rail | PASS — nói rõ chưa có quyền thay đổi |
| Pack Recalled | Safety notice | PASS — không hứa compensation |
| Already Self | Receipt | PASS — không duplicate, restrained delight |
| Claimed Other | Masked claimant + support card | PASS — không lộ danh tính/đổ lỗi |
| Ownership Detail / Access Source Detail | Ownership compass + provenance stack | PASS — ownership, household access và từng nguồn hiệu lực tách riêng; read-only ẩn owner identity |
| Ownership Center | Two-source dashboard, empty, cached read-only and error variants | PASS — ownership và access tách riêng ở mọi state áp dụng |

## Trust and ethics

- Một CTA chính; secondary action có hierarchy thấp hơn.
- Không dark pattern, urgency/scarcity, review/trust badge giả hoặc upsell hướng tới trẻ.
- Public Card ID không cấp ownership; private secret chỉ xuất hiện dưới dạng che.
- Claim khác account không hiển thị tên, Household, device, order hoặc thời điểm.
- Support chỉ dẫn quy trình; không direct grant/approve/publish entitlement.
- Activation Success xác nhận đúng một owned core đã commit và nói rõ quyền dùng trong gia đình không tự thay đổi.

## Pending human gates and observations

- Canonical Be Vietnam Pro binary chưa có trong repo; BA harness dùng Segoe UI fallback và cần kiểm tra lại khi production typography asset được cung cấp.
- Human visual reviewer chưa được chỉ định; trạng thái vẫn `PENDING`, không có approved baseline.

## Human gate

- Status: **PENDING**
- Reviewer: **UNASSIGNED**
- Approved baseline: **NONE**
