# Identity & Household Screen Gallery

Gallery baseline 1.1 kiểm kê 21 manifest canonical: 19 màn đã render tổng cộng 888 PNG và 2 màn mới chỉ có Requirement/manifest. Manifest và filesystem phải khớp tuyệt đối; prototype generic phải fail closed và metadata kỹ thuật không được dùng làm UI review candidate. Human visual approval của toàn bộ màn vẫn `PENDING`.

## SCREEN-IH-PARENT-HOME — Không gian gia đình

- Authority: `PROVISIONAL_PENDING_ODG_009`; cần cấp canonical `F-*`.
- Direction: Editorial Family Hub; Product Owner chọn hướng triển khai ngày
  `2026-07-29`.
- Implementation render: 11 state áp dụng × 4 viewport = 44 Flutter
  candidates từ production widget.
- Final Flutter visual parity approval: `PENDING`.
- [Requirement](../../requirements/01_identity_household/screens/SCREEN-IH-PARENT-HOME.md)
  · [Manifest](../../../design/screens/identity-household/SCREEN-IH-PARENT-HOME/screen-manifest.json)
  · [390×844](../../../apps/family_mobile/test/goldens/pending/identity_household/SCREEN-IH-PARENT-HOME__DEFAULT__390x844__v1.png)
  · [1024×1366](../../../apps/family_mobile/test/goldens/pending/identity_household/SCREEN-IH-PARENT-HOME__DEFAULT__1024x1366__v1.png)
  · [1440×900](../../../apps/family_mobile/test/goldens/pending/identity_household/SCREEN-IH-PARENT-HOME__DEFAULT__1440x900__v1.png)

## F-001 — Khởi động ứng dụng và kiểm tra phiên

- Direction: production high-fidelity Trust Layer; bản wireframe v1 đã bị loại.
- Render method: `STATIC_HTML_CHROME_HEADLESS`
- Coverage: 10 state áp dụng × 4 viewport = 40 PNG.
- Human visual approval: `PENDING`

### Visual evidence

- Source: `prototypes/identity-household/index.html?screen=F-001&state=<STATE_ID>&captureWidth=<WIDTH>`
- Render method: `STATIC_HTML_CHROME_HEADLESS`
- Token: `1.1.0`
- Logo: `design/brand/active-playbook-lockup-vertical.png`
- Visual direction: production high-fidelity Trust Layer; không phải BA wireframe.
- Adaptive direction: full-viewport background; Trust rail tối đa `960`, rail
  đọc/CTA tối đa `520`; header theo rail và short-height reflow hai cột. Không
  dùng fixed phone canvas hoặc orientation/device branch.
- Human visual approval: `PENDING`

### F-001 / DEFAULT

- [390x844](../../../design/screens/identity-household/F-001/F-001__DEFAULT__390x844__v5.png)
- [360x800](../../../design/screens/identity-household/F-001/F-001__DEFAULT__360x800__v5.png)
- [430x932](../../../design/screens/identity-household/F-001/F-001__DEFAULT__430x932__v5.png)
- [1024x1366](../../../design/screens/identity-household/F-001/F-001__DEFAULT__1024x1366__v5.png)

### F-001 / LOADING

- [390x844](../../../design/screens/identity-household/F-001/F-001__LOADING__390x844__v5.png)
- [360x800](../../../design/screens/identity-household/F-001/F-001__LOADING__360x800__v5.png)
- [430x932](../../../design/screens/identity-household/F-001/F-001__LOADING__430x932__v5.png)
- [1024x1366](../../../design/screens/identity-household/F-001/F-001__LOADING__1024x1366__v5.png)

### F-001 / SUCCESS

- [390x844](../../../design/screens/identity-household/F-001/F-001__SUCCESS__390x844__v5.png)
- [360x800](../../../design/screens/identity-household/F-001/F-001__SUCCESS__360x800__v5.png)
- [430x932](../../../design/screens/identity-household/F-001/F-001__SUCCESS__430x932__v5.png)
- [1024x1366](../../../design/screens/identity-household/F-001/F-001__SUCCESS__1024x1366__v5.png)

### F-001 / ERROR_RECOVERABLE

- [390x844](../../../design/screens/identity-household/F-001/F-001__ERROR_RECOVERABLE__390x844__v5.png)
- [360x800](../../../design/screens/identity-household/F-001/F-001__ERROR_RECOVERABLE__360x800__v5.png)
- [430x932](../../../design/screens/identity-household/F-001/F-001__ERROR_RECOVERABLE__430x932__v5.png)
- [1024x1366](../../../design/screens/identity-household/F-001/F-001__ERROR_RECOVERABLE__1024x1366__v5.png)

### F-001 / ERROR_BLOCKING

- [390x844](../../../design/screens/identity-household/F-001/F-001__ERROR_BLOCKING__390x844__v5.png)
- [360x800](../../../design/screens/identity-household/F-001/F-001__ERROR_BLOCKING__360x800__v5.png)
- [430x932](../../../design/screens/identity-household/F-001/F-001__ERROR_BLOCKING__430x932__v5.png)
- [1024x1366](../../../design/screens/identity-household/F-001/F-001__ERROR_BLOCKING__1024x1366__v5.png)

### F-001 / OFFLINE

- [390x844](../../../design/screens/identity-household/F-001/F-001__OFFLINE__390x844__v5.png)
- [360x800](../../../design/screens/identity-household/F-001/F-001__OFFLINE__360x800__v5.png)
- [430x932](../../../design/screens/identity-household/F-001/F-001__OFFLINE__430x932__v5.png)
- [1024x1366](../../../design/screens/identity-household/F-001/F-001__OFFLINE__1024x1366__v5.png)

### F-001 / SESSION_EXPIRED

- [390x844](../../../design/screens/identity-household/F-001/F-001__SESSION_EXPIRED__390x844__v5.png)
- [360x800](../../../design/screens/identity-household/F-001/F-001__SESSION_EXPIRED__360x800__v5.png)
- [430x932](../../../design/screens/identity-household/F-001/F-001__SESSION_EXPIRED__430x932__v5.png)
- [1024x1366](../../../design/screens/identity-household/F-001/F-001__SESSION_EXPIRED__1024x1366__v5.png)

### F-001 / READ_ONLY

- [390x844](../../../design/screens/identity-household/F-001/F-001__READ_ONLY__390x844__v5.png)
- [360x800](../../../design/screens/identity-household/F-001/F-001__READ_ONLY__360x800__v5.png)
- [430x932](../../../design/screens/identity-household/F-001/F-001__READ_ONLY__430x932__v5.png)
- [1024x1366](../../../design/screens/identity-household/F-001/F-001__READ_ONLY__1024x1366__v5.png)

### F-001 / REDUCED_MOTION

- [390x844](../../../design/screens/identity-household/F-001/F-001__REDUCED_MOTION__390x844__v5.png)
- [360x800](../../../design/screens/identity-household/F-001/F-001__REDUCED_MOTION__360x800__v5.png)
- [430x932](../../../design/screens/identity-household/F-001/F-001__REDUCED_MOTION__430x932__v5.png)
- [1024x1366](../../../design/screens/identity-household/F-001/F-001__REDUCED_MOTION__1024x1366__v5.png)

### F-001 / LARGE_TEXT

- [390x844](../../../design/screens/identity-household/F-001/F-001__LARGE_TEXT__390x844__v5.png)
- [360x800](../../../design/screens/identity-household/F-001/F-001__LARGE_TEXT__360x800__v5.png)
- [430x932](../../../design/screens/identity-household/F-001/F-001__LARGE_TEXT__430x932__v5.png)
- [1024x1366](../../../design/screens/identity-household/F-001/F-001__LARGE_TEXT__1024x1366__v5.png)

## F-003 — Đăng nhập hoặc đăng ký người lớn

- Direction: `Spatial Identity`, production high-fidelity Trust Layer; không hiển thị quy tắc vận hành nội bộ như nội dung hướng dẫn người dùng.
- Source: `prototypes/identity-household/index.html?screen=F-003&state=<STATE_ID>&variant=spatial&captureWidth=<WIDTH>`
- Render method: `STATIC_HTML_CHROME_HEADLESS`
- Coverage: 8 state áp dụng × 4 viewport = 32 PNG v5; full-viewport background
  và capture width đã được xác nhận ở phone/tablet.
- Flutter source: `apps/family_mobile/lib/features/identity/adult_entry/`
- Account-enumeration safety: SUCCESS dùng phản hồi trung tính, không xác nhận email có tài khoản hay không.
- Human visual approval: `PENDING`

### Visual evidence

- **DEFAULT:** [390x844](../../../design/screens/identity-household/F-003/F-003__DEFAULT__390x844__v5.png) · [360x800](../../../design/screens/identity-household/F-003/F-003__DEFAULT__360x800__v5.png) · [430x932](../../../design/screens/identity-household/F-003/F-003__DEFAULT__430x932__v5.png) · [1024x1366](../../../design/screens/identity-household/F-003/F-003__DEFAULT__1024x1366__v5.png)
- **LOADING:** [390x844](../../../design/screens/identity-household/F-003/F-003__LOADING__390x844__v5.png) · [360x800](../../../design/screens/identity-household/F-003/F-003__LOADING__360x800__v5.png) · [430x932](../../../design/screens/identity-household/F-003/F-003__LOADING__430x932__v5.png) · [1024x1366](../../../design/screens/identity-household/F-003/F-003__LOADING__1024x1366__v5.png)
- **SUCCESS:** [390x844](../../../design/screens/identity-household/F-003/F-003__SUCCESS__390x844__v5.png) · [360x800](../../../design/screens/identity-household/F-003/F-003__SUCCESS__360x800__v5.png) · [430x932](../../../design/screens/identity-household/F-003/F-003__SUCCESS__430x932__v5.png) · [1024x1366](../../../design/screens/identity-household/F-003/F-003__SUCCESS__1024x1366__v5.png)
- **ERROR_RECOVERABLE:** [390x844](../../../design/screens/identity-household/F-003/F-003__ERROR_RECOVERABLE__390x844__v5.png) · [360x800](../../../design/screens/identity-household/F-003/F-003__ERROR_RECOVERABLE__360x800__v5.png) · [430x932](../../../design/screens/identity-household/F-003/F-003__ERROR_RECOVERABLE__430x932__v5.png) · [1024x1366](../../../design/screens/identity-household/F-003/F-003__ERROR_RECOVERABLE__1024x1366__v5.png)
- **ERROR_BLOCKING:** [390x844](../../../design/screens/identity-household/F-003/F-003__ERROR_BLOCKING__390x844__v5.png) · [360x800](../../../design/screens/identity-household/F-003/F-003__ERROR_BLOCKING__360x800__v5.png) · [430x932](../../../design/screens/identity-household/F-003/F-003__ERROR_BLOCKING__430x932__v5.png) · [1024x1366](../../../design/screens/identity-household/F-003/F-003__ERROR_BLOCKING__1024x1366__v5.png)
- **OFFLINE:** [390x844](../../../design/screens/identity-household/F-003/F-003__OFFLINE__390x844__v5.png) · [360x800](../../../design/screens/identity-household/F-003/F-003__OFFLINE__360x800__v5.png) · [430x932](../../../design/screens/identity-household/F-003/F-003__OFFLINE__430x932__v5.png) · [1024x1366](../../../design/screens/identity-household/F-003/F-003__OFFLINE__1024x1366__v5.png)
- **REDUCED_MOTION:** [390x844](../../../design/screens/identity-household/F-003/F-003__REDUCED_MOTION__390x844__v5.png) · [360x800](../../../design/screens/identity-household/F-003/F-003__REDUCED_MOTION__360x800__v5.png) · [430x932](../../../design/screens/identity-household/F-003/F-003__REDUCED_MOTION__430x932__v5.png) · [1024x1366](../../../design/screens/identity-household/F-003/F-003__REDUCED_MOTION__1024x1366__v5.png)
- **LARGE_TEXT:** [390x844](../../../design/screens/identity-household/F-003/F-003__LARGE_TEXT__390x844__v5.png) · [360x800](../../../design/screens/identity-household/F-003/F-003__LARGE_TEXT__360x800__v5.png) · [430x932](../../../design/screens/identity-household/F-003/F-003__LARGE_TEXT__430x932__v5.png) · [1024x1366](../../../design/screens/identity-household/F-003/F-003__LARGE_TEXT__1024x1366__v5.png)

## F-004 — Đăng ký hoặc xác thực bằng Passkey

- Direction: `Device Passage`, production high-fidelity Trust Layer.
- Source: `prototypes/identity-household/index.html?screen=F-004&state=<STATE_ID>&captureWidth=<WIDTH>`
- Render method: `STATIC_HTML_CHROME_HEADLESS`
- Coverage: 12 state áp dụng × 4 viewport = 48 PNG v3.
- Product baseline: Passkey là phương thức chính, email OTP là dự phòng; recent-auth TTL áp dụng server-side theo OD-002 và provider nằm sau registry theo OD-065.
- Human visual approval: `PENDING`

### Visual evidence

- **DEFAULT:** [390x844](../../../design/screens/identity-household/F-004/F-004__DEFAULT__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-004/F-004__DEFAULT__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-004/F-004__DEFAULT__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-004/F-004__DEFAULT__1024x1366__v3.png)
- **LOADING:** [390x844](../../../design/screens/identity-household/F-004/F-004__LOADING__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-004/F-004__LOADING__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-004/F-004__LOADING__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-004/F-004__LOADING__1024x1366__v3.png)
- **SUCCESS:** [390x844](../../../design/screens/identity-household/F-004/F-004__SUCCESS__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-004/F-004__SUCCESS__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-004/F-004__SUCCESS__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-004/F-004__SUCCESS__1024x1366__v3.png)
- **ERROR_RECOVERABLE:** [390x844](../../../design/screens/identity-household/F-004/F-004__ERROR_RECOVERABLE__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-004/F-004__ERROR_RECOVERABLE__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-004/F-004__ERROR_RECOVERABLE__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-004/F-004__ERROR_RECOVERABLE__1024x1366__v3.png)
- **ERROR_BLOCKING:** [390x844](../../../design/screens/identity-household/F-004/F-004__ERROR_BLOCKING__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-004/F-004__ERROR_BLOCKING__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-004/F-004__ERROR_BLOCKING__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-004/F-004__ERROR_BLOCKING__1024x1366__v3.png)
- **OFFLINE:** [390x844](../../../design/screens/identity-household/F-004/F-004__OFFLINE__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-004/F-004__OFFLINE__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-004/F-004__OFFLINE__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-004/F-004__OFFLINE__1024x1366__v3.png)
- **PERMISSION_REQUIRED:** [390x844](../../../design/screens/identity-household/F-004/F-004__PERMISSION_REQUIRED__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-004/F-004__PERMISSION_REQUIRED__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-004/F-004__PERMISSION_REQUIRED__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-004/F-004__PERMISSION_REQUIRED__1024x1366__v3.png)
- **PERMISSION_DENIED:** [390x844](../../../design/screens/identity-household/F-004/F-004__PERMISSION_DENIED__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-004/F-004__PERMISSION_DENIED__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-004/F-004__PERMISSION_DENIED__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-004/F-004__PERMISSION_DENIED__1024x1366__v3.png)
- **SESSION_EXPIRED:** [390x844](../../../design/screens/identity-household/F-004/F-004__SESSION_EXPIRED__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-004/F-004__SESSION_EXPIRED__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-004/F-004__SESSION_EXPIRED__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-004/F-004__SESSION_EXPIRED__1024x1366__v3.png)
- **CONFIRMATION:** [390x844](../../../design/screens/identity-household/F-004/F-004__CONFIRMATION__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-004/F-004__CONFIRMATION__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-004/F-004__CONFIRMATION__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-004/F-004__CONFIRMATION__1024x1366__v3.png)
- **REDUCED_MOTION:** [390x844](../../../design/screens/identity-household/F-004/F-004__REDUCED_MOTION__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-004/F-004__REDUCED_MOTION__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-004/F-004__REDUCED_MOTION__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-004/F-004__REDUCED_MOTION__1024x1366__v3.png)
- **LARGE_TEXT:** [390x844](../../../design/screens/identity-household/F-004/F-004__LARGE_TEXT__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-004/F-004__LARGE_TEXT__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-004/F-004__LARGE_TEXT__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-004/F-004__LARGE_TEXT__1024x1366__v3.png)

## F-005 — Xác minh Email OTP fallback

- Direction: `Email Signal`, production high-fidelity Trust Layer.
- Source: `prototypes/identity-household/index.html?screen=F-005&state=<STATE_ID>&captureWidth=<WIDTH>`
- Render method: `STATIC_HTML_CHROME_HEADLESS`
- Coverage: 8 state áp dụng × 4 viewport = 32 PNG v3.
- Privacy: email fixture được che; không chứa OTP thật hoặc production data.
- Contract gate: trường OTP không đóng cứng số chữ số; `01:48` chỉ là deterministic visual fixture, không phải TTL policy.
- Human visual approval: `PENDING`

### Visual evidence

- **DEFAULT:** [390x844](../../../design/screens/identity-household/F-005/F-005__DEFAULT__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-005/F-005__DEFAULT__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-005/F-005__DEFAULT__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-005/F-005__DEFAULT__1024x1366__v3.png)
- **LOADING:** [390x844](../../../design/screens/identity-household/F-005/F-005__LOADING__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-005/F-005__LOADING__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-005/F-005__LOADING__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-005/F-005__LOADING__1024x1366__v3.png)
- **SUCCESS:** [390x844](../../../design/screens/identity-household/F-005/F-005__SUCCESS__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-005/F-005__SUCCESS__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-005/F-005__SUCCESS__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-005/F-005__SUCCESS__1024x1366__v3.png)
- **ERROR_RECOVERABLE:** [390x844](../../../design/screens/identity-household/F-005/F-005__ERROR_RECOVERABLE__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-005/F-005__ERROR_RECOVERABLE__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-005/F-005__ERROR_RECOVERABLE__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-005/F-005__ERROR_RECOVERABLE__1024x1366__v3.png)
- **ERROR_BLOCKING:** [390x844](../../../design/screens/identity-household/F-005/F-005__ERROR_BLOCKING__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-005/F-005__ERROR_BLOCKING__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-005/F-005__ERROR_BLOCKING__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-005/F-005__ERROR_BLOCKING__1024x1366__v3.png)
- **OFFLINE:** [390x844](../../../design/screens/identity-household/F-005/F-005__OFFLINE__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-005/F-005__OFFLINE__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-005/F-005__OFFLINE__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-005/F-005__OFFLINE__1024x1366__v3.png)
- **REDUCED_MOTION:** [390x844](../../../design/screens/identity-household/F-005/F-005__REDUCED_MOTION__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-005/F-005__REDUCED_MOTION__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-005/F-005__REDUCED_MOTION__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-005/F-005__REDUCED_MOTION__1024x1366__v3.png)
- **LARGE_TEXT:** [390x844](../../../design/screens/identity-household/F-005/F-005__LARGE_TEXT__390x844__v3.png) · [360x800](../../../design/screens/identity-household/F-005/F-005__LARGE_TEXT__360x800__v3.png) · [430x932](../../../design/screens/identity-household/F-005/F-005__LARGE_TEXT__430x932__v3.png) · [1024x1366](../../../design/screens/identity-household/F-005/F-005__LARGE_TEXT__1024x1366__v3.png)

## F-006 — Lấy lại quyền truy cập

- Direction: `Safe Return Path`, production high-fidelity Trust Layer.
- Source: `prototypes/identity-household/index.html?screen=F-006&state=<STATE_ID>&captureWidth=<WIDTH>`
- Render method: `STATIC_HTML_CHROME_HEADLESS`
- Coverage: 10 state áp dụng × 4 viewport = 40 PNG v1.
- Owner Decision boundary: chưa chọn phương thức xác minh, TTL hoặc quy trình chuyển Owner; không cam kết kết quả và không tiết lộ tài khoản tồn tại.
- Stateful hero: cổng, đường dẫn, điểm đến và dấu hiệu trạng thái thay đổi thực sự; `REDUCED_MOTION` bỏ đường chuyển động trang trí.
- User-language gate: `PASSED` trên 40 render; không có thuật ngữ code/vận hành hoặc ID nội bộ trên UI.
- Human visual approval: `PENDING`

### Visual evidence

- **DEFAULT:** [390x844](../../../design/screens/identity-household/F-006/F-006__DEFAULT__390x844__v1.png) · [360x800](../../../design/screens/identity-household/F-006/F-006__DEFAULT__360x800__v1.png) · [430x932](../../../design/screens/identity-household/F-006/F-006__DEFAULT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-006/F-006__DEFAULT__1024x1366__v1.png)
- **LOADING:** [390x844](../../../design/screens/identity-household/F-006/F-006__LOADING__390x844__v1.png) · [360x800](../../../design/screens/identity-household/F-006/F-006__LOADING__360x800__v1.png) · [430x932](../../../design/screens/identity-household/F-006/F-006__LOADING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-006/F-006__LOADING__1024x1366__v1.png)
- **SUCCESS:** [390x844](../../../design/screens/identity-household/F-006/F-006__SUCCESS__390x844__v1.png) · [360x800](../../../design/screens/identity-household/F-006/F-006__SUCCESS__360x800__v1.png) · [430x932](../../../design/screens/identity-household/F-006/F-006__SUCCESS__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-006/F-006__SUCCESS__1024x1366__v1.png)
- **ERROR_RECOVERABLE:** [390x844](../../../design/screens/identity-household/F-006/F-006__ERROR_RECOVERABLE__390x844__v1.png) · [360x800](../../../design/screens/identity-household/F-006/F-006__ERROR_RECOVERABLE__360x800__v1.png) · [430x932](../../../design/screens/identity-household/F-006/F-006__ERROR_RECOVERABLE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-006/F-006__ERROR_RECOVERABLE__1024x1366__v1.png)
- **ERROR_BLOCKING:** [390x844](../../../design/screens/identity-household/F-006/F-006__ERROR_BLOCKING__390x844__v1.png) · [360x800](../../../design/screens/identity-household/F-006/F-006__ERROR_BLOCKING__360x800__v1.png) · [430x932](../../../design/screens/identity-household/F-006/F-006__ERROR_BLOCKING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-006/F-006__ERROR_BLOCKING__1024x1366__v1.png)
- **OFFLINE:** [390x844](../../../design/screens/identity-household/F-006/F-006__OFFLINE__390x844__v1.png) · [360x800](../../../design/screens/identity-household/F-006/F-006__OFFLINE__360x800__v1.png) · [430x932](../../../design/screens/identity-household/F-006/F-006__OFFLINE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-006/F-006__OFFLINE__1024x1366__v1.png)
- **READ_ONLY:** [390x844](../../../design/screens/identity-household/F-006/F-006__READ_ONLY__390x844__v1.png) · [360x800](../../../design/screens/identity-household/F-006/F-006__READ_ONLY__360x800__v1.png) · [430x932](../../../design/screens/identity-household/F-006/F-006__READ_ONLY__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-006/F-006__READ_ONLY__1024x1366__v1.png)
- **CONFIRMATION:** [390x844](../../../design/screens/identity-household/F-006/F-006__CONFIRMATION__390x844__v1.png) · [360x800](../../../design/screens/identity-household/F-006/F-006__CONFIRMATION__360x800__v1.png) · [430x932](../../../design/screens/identity-household/F-006/F-006__CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-006/F-006__CONFIRMATION__1024x1366__v1.png)
- **REDUCED_MOTION:** [390x844](../../../design/screens/identity-household/F-006/F-006__REDUCED_MOTION__390x844__v1.png) · [360x800](../../../design/screens/identity-household/F-006/F-006__REDUCED_MOTION__360x800__v1.png) · [430x932](../../../design/screens/identity-household/F-006/F-006__REDUCED_MOTION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-006/F-006__REDUCED_MOTION__1024x1366__v1.png)
- **LARGE_TEXT:** [390x844](../../../design/screens/identity-household/F-006/F-006__LARGE_TEXT__390x844__v1.png) · [360x800](../../../design/screens/identity-household/F-006/F-006__LARGE_TEXT__360x800__v1.png) · [430x932](../../../design/screens/identity-household/F-006/F-006__LARGE_TEXT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-006/F-006__LARGE_TEXT__1024x1366__v1.png)

## F-007 — Đồng thuận và dữ liệu tối thiểu

- Direction: `Transparent Data Map`, production high-fidelity Trust Layer theo ngôn ngữ hiện đại, khoa học và tiết chế.
- Source: `apps/family_mobile/lib/features/household/data_transparency/presentation/data_transparency_screen.dart`
- Render method: `FLUTTER_GOLDEN`
- Coverage: 11 state áp dụng × 4 viewport = `44 PNG v1 / PENDING_HUMAN_REVIEW`.
- Owner Decision boundary: không hiển thị loại, số lượng, default hoặc toggle
  đồng thuận khi `OD-043` còn mở; CTA đầu chỉ mở xác nhận và destination chi
  tiết fail closed, không ghi consent.
- User-language gate: `PASSED` trên 11 state; bốn state không áp dụng fail closed.
- Human visual approval: `PENDING`

### Visual evidence

- **DEFAULT:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__DEFAULT__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__DEFAULT__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__DEFAULT__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__DEFAULT__1024x1366__v1.png)
- **LOADING:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__LOADING__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__LOADING__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__LOADING__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__LOADING__1024x1366__v1.png)
- **SUCCESS:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__SUCCESS__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__SUCCESS__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__SUCCESS__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__SUCCESS__1024x1366__v1.png)
- **ERROR_RECOVERABLE:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__ERROR_RECOVERABLE__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__ERROR_RECOVERABLE__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__ERROR_RECOVERABLE__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__ERROR_RECOVERABLE__1024x1366__v1.png)
- **ERROR_BLOCKING:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__ERROR_BLOCKING__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__ERROR_BLOCKING__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__ERROR_BLOCKING__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__ERROR_BLOCKING__1024x1366__v1.png)
- **OFFLINE:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__OFFLINE__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__OFFLINE__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__OFFLINE__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__OFFLINE__1024x1366__v1.png)
- **SESSION_EXPIRED:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__SESSION_EXPIRED__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__SESSION_EXPIRED__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__SESSION_EXPIRED__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__SESSION_EXPIRED__1024x1366__v1.png)
- **READ_ONLY:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__READ_ONLY__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__READ_ONLY__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__READ_ONLY__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__READ_ONLY__1024x1366__v1.png)
- **CONFIRMATION:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__CONFIRMATION__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__CONFIRMATION__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__CONFIRMATION__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__CONFIRMATION__1024x1366__v1.png)
- **REDUCED_MOTION:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__REDUCED_MOTION__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__REDUCED_MOTION__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__REDUCED_MOTION__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__REDUCED_MOTION__1024x1366__v1.png)
- **LARGE_TEXT:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__LARGE_TEXT__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__LARGE_TEXT__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__LARGE_TEXT__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-007__LARGE_TEXT__1024x1366__v1.png)

## F-008 — Tạo không gian gia đình

- Direction: `Shared Home Blueprint`, high-fidelity Trust Layer bình tĩnh, sáng và có cấu trúc.
- Canonical source: `apps/family_mobile/lib/features/household/household_creation/presentation/household_creation_screen.dart`
- Deterministic renderer: `apps/family_mobile/test/features/household/household_creation/household_creation_golden_test.dart`
- Render method: `FLUTTER_GOLDEN`
- Coverage: 10 state áp dụng × 4 viewport = 40 PNG v1; `EMPTY`, `PERMISSION_REQUIRED`, `READ_ONLY`, `CONFIRMATION`, `DESTRUCTIVE_CONFIRMATION` NOT APPLICABLE.
- Product boundary: tên hiển thị là tùy chọn; tạo đúng một Owner ban đầu; giới hạn và transfer policy được Core API thực thi, không tạo upgrade path.
- Trust boundary: nói rõ người tạo quản lý không gian trước tiên và chưa có hồ sơ trẻ/lời mời nào được tạo.
- Responsive boundary: một background liên tục trên phone/tablet/wide window; content rail co giãn và cuộn tới CTA khi bàn phím mở hoặc text scale 200%.
- User-language gate: automated `PASSED`; không có thuật ngữ code/vận hành hoặc ID nội bộ trên UI.
- Human visual approval: `PENDING`

### Visual evidence

- **DEFAULT:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__DEFAULT__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__DEFAULT__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__DEFAULT__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__DEFAULT__1024x1366__v1.png)
- **LOADING:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__LOADING__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__LOADING__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__LOADING__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__LOADING__1024x1366__v1.png)
- **SUCCESS:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__SUCCESS__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__SUCCESS__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__SUCCESS__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__SUCCESS__1024x1366__v1.png)
- **ERROR_RECOVERABLE:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__ERROR_RECOVERABLE__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__ERROR_RECOVERABLE__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__ERROR_RECOVERABLE__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__ERROR_RECOVERABLE__1024x1366__v1.png)
- **ERROR_BLOCKING:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__ERROR_BLOCKING__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__ERROR_BLOCKING__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__ERROR_BLOCKING__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__ERROR_BLOCKING__1024x1366__v1.png)
- **OFFLINE:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__OFFLINE__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__OFFLINE__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__OFFLINE__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__OFFLINE__1024x1366__v1.png)
- **PERMISSION_DENIED:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__PERMISSION_DENIED__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__PERMISSION_DENIED__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__PERMISSION_DENIED__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__PERMISSION_DENIED__1024x1366__v1.png)
- **SESSION_EXPIRED:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__SESSION_EXPIRED__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__SESSION_EXPIRED__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__SESSION_EXPIRED__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__SESSION_EXPIRED__1024x1366__v1.png)
- **REDUCED_MOTION:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__REDUCED_MOTION__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__REDUCED_MOTION__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__REDUCED_MOTION__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__REDUCED_MOTION__1024x1366__v1.png)
- **LARGE_TEXT:** [360x800](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__LARGE_TEXT__360x800__v1.png) · [390x844](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__LARGE_TEXT__390x844__v1.png) · [430x932](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__LARGE_TEXT__430x932__v1.png) · [1024x1366](../../../apps/family_mobile/test/goldens/pending/identity_household/F-008__LARGE_TEXT__1024x1366__v1.png)

## F-038 — Mời một người lớn

- Direction: `Clear Invitation Composer`, high-fidelity Trust Layer với form permission-aware và bước xem lại riêng trước command.
- Source: `prototypes/identity-household/index.html?screen=F-038&state=<STATE_ID>&captureWidth=<WIDTH>`
- Dedicated renderer: `member-invite.js`; `member-invite.css`; reproducible harness `render-f038.cjs`.
- Render method: `STATIC_HTML_CHROME_HEADLESS`
- Coverage: 11 state áp dụng × 4 viewport = 44 PNG v1; `EMPTY`, `PERMISSION_REQUIRED`, `READ_ONLY`, `DESTRUCTIVE_CONFIRMATION` NOT APPLICABLE.
- Product boundary: tối đa 4 Caregiver, đúng 1 Owner và tối đa 1 Co-admin; permission theo `IH_INVITE_CREATE`; không có upgrade hoặc multi-owner option.
- Trust boundary: recipient, participation, child/content access và expiry được xem lại trước gửi; success không đồng nghĩa membership/access.
- Child safety: chỉ masked email và nickname synthetic; không child auth, exact DOB, photo, voice, credential hoặc fake product data.
- User-language gate: `PASSED` trên 11 state cho visible/accessibility copy.
- Human visual approval: `PENDING`

### Visual evidence

- **DEFAULT:** [360x800](../../../design/screens/identity-household/F-038/F-038__DEFAULT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-038/F-038__DEFAULT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-038/F-038__DEFAULT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-038/F-038__DEFAULT__1024x1366__v1.png)
- **LOADING:** [360x800](../../../design/screens/identity-household/F-038/F-038__LOADING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-038/F-038__LOADING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-038/F-038__LOADING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-038/F-038__LOADING__1024x1366__v1.png)
- **SUCCESS:** [360x800](../../../design/screens/identity-household/F-038/F-038__SUCCESS__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-038/F-038__SUCCESS__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-038/F-038__SUCCESS__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-038/F-038__SUCCESS__1024x1366__v1.png)
- **ERROR_RECOVERABLE:** [360x800](../../../design/screens/identity-household/F-038/F-038__ERROR_RECOVERABLE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-038/F-038__ERROR_RECOVERABLE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-038/F-038__ERROR_RECOVERABLE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-038/F-038__ERROR_RECOVERABLE__1024x1366__v1.png)
- **ERROR_BLOCKING:** [360x800](../../../design/screens/identity-household/F-038/F-038__ERROR_BLOCKING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-038/F-038__ERROR_BLOCKING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-038/F-038__ERROR_BLOCKING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-038/F-038__ERROR_BLOCKING__1024x1366__v1.png)
- **OFFLINE:** [360x800](../../../design/screens/identity-household/F-038/F-038__OFFLINE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-038/F-038__OFFLINE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-038/F-038__OFFLINE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-038/F-038__OFFLINE__1024x1366__v1.png)
- **PERMISSION_DENIED:** [360x800](../../../design/screens/identity-household/F-038/F-038__PERMISSION_DENIED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-038/F-038__PERMISSION_DENIED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-038/F-038__PERMISSION_DENIED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-038/F-038__PERMISSION_DENIED__1024x1366__v1.png)
- **SESSION_EXPIRED:** [360x800](../../../design/screens/identity-household/F-038/F-038__SESSION_EXPIRED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-038/F-038__SESSION_EXPIRED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-038/F-038__SESSION_EXPIRED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-038/F-038__SESSION_EXPIRED__1024x1366__v1.png)
- **CONFIRMATION:** [360x800](../../../design/screens/identity-household/F-038/F-038__CONFIRMATION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-038/F-038__CONFIRMATION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-038/F-038__CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-038/F-038__CONFIRMATION__1024x1366__v1.png)
- **REDUCED_MOTION:** [360x800](../../../design/screens/identity-household/F-038/F-038__REDUCED_MOTION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-038/F-038__REDUCED_MOTION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-038/F-038__REDUCED_MOTION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-038/F-038__REDUCED_MOTION__1024x1366__v1.png)
- **LARGE_TEXT:** [360x800](../../../design/screens/identity-household/F-038/F-038__LARGE_TEXT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-038/F-038__LARGE_TEXT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-038/F-038__LARGE_TEXT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-038/F-038__LARGE_TEXT__1024x1366__v1.png)

## F-039 — Chi tiết thành viên, thay đổi quyền hoặc thu hồi

- Direction: `Access Orbit`, high-fidelity Trust Layer với member summary, lựa chọn non-owner và tác động trước/sau.
- Source: `prototypes/identity-household/index.html?screen=F-039&state=<STATE_ID>&captureWidth=<WIDTH>`
- Render method: `STATIC_HTML_CHROME_HEADLESS`
- Coverage: 14 state áp dụng × 4 viewport = 56 PNG v1; `EMPTY` NOT APPLICABLE.
- Product boundary: không hiển thị commerce/upgrade; màn này không cho demote hoặc chuyển Owner, còn Core API bảo vệ exactly-one-Owner và transfer acceptance.
- Trust boundary: success chỉ sau commit; stale/audit/offline/denied đều nói rõ quyền trước đó còn nguyên.
- Child safety: chỉ hiển thị count hồ sơ trẻ; không raw child data, credential, exact DOB, ảnh hoặc giọng nói.
- User-language gate: `PASSED`; không có state/role/API/Owner Decision ID hoặc thuật ngữ vận hành trên UI.
- Human visual approval: `PENDING`

### Visual evidence

- **DEFAULT:** [360x800](../../../design/screens/identity-household/F-039/F-039__DEFAULT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__DEFAULT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__DEFAULT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__DEFAULT__1024x1366__v1.png)
- **LOADING:** [360x800](../../../design/screens/identity-household/F-039/F-039__LOADING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__LOADING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__LOADING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__LOADING__1024x1366__v1.png)
- **SUCCESS:** [360x800](../../../design/screens/identity-household/F-039/F-039__SUCCESS__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__SUCCESS__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__SUCCESS__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__SUCCESS__1024x1366__v1.png)
- **ERROR_RECOVERABLE:** [360x800](../../../design/screens/identity-household/F-039/F-039__ERROR_RECOVERABLE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__ERROR_RECOVERABLE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__ERROR_RECOVERABLE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__ERROR_RECOVERABLE__1024x1366__v1.png)
- **ERROR_BLOCKING:** [360x800](../../../design/screens/identity-household/F-039/F-039__ERROR_BLOCKING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__ERROR_BLOCKING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__ERROR_BLOCKING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__ERROR_BLOCKING__1024x1366__v1.png)
- **OFFLINE:** [360x800](../../../design/screens/identity-household/F-039/F-039__OFFLINE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__OFFLINE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__OFFLINE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__OFFLINE__1024x1366__v1.png)
- **PERMISSION_REQUIRED:** [360x800](../../../design/screens/identity-household/F-039/F-039__PERMISSION_REQUIRED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__PERMISSION_REQUIRED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__PERMISSION_REQUIRED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__PERMISSION_REQUIRED__1024x1366__v1.png)
- **PERMISSION_DENIED:** [360x800](../../../design/screens/identity-household/F-039/F-039__PERMISSION_DENIED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__PERMISSION_DENIED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__PERMISSION_DENIED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__PERMISSION_DENIED__1024x1366__v1.png)
- **SESSION_EXPIRED:** [360x800](../../../design/screens/identity-household/F-039/F-039__SESSION_EXPIRED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__SESSION_EXPIRED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__SESSION_EXPIRED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__SESSION_EXPIRED__1024x1366__v1.png)
- **READ_ONLY:** [360x800](../../../design/screens/identity-household/F-039/F-039__READ_ONLY__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__READ_ONLY__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__READ_ONLY__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__READ_ONLY__1024x1366__v1.png)
- **CONFIRMATION:** [360x800](../../../design/screens/identity-household/F-039/F-039__CONFIRMATION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__CONFIRMATION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__CONFIRMATION__1024x1366__v1.png)
- **DESTRUCTIVE_CONFIRMATION:** [360x800](../../../design/screens/identity-household/F-039/F-039__DESTRUCTIVE_CONFIRMATION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__DESTRUCTIVE_CONFIRMATION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__DESTRUCTIVE_CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__DESTRUCTIVE_CONFIRMATION__1024x1366__v1.png)
- **REDUCED_MOTION:** [360x800](../../../design/screens/identity-household/F-039/F-039__REDUCED_MOTION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__REDUCED_MOTION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__REDUCED_MOTION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__REDUCED_MOTION__1024x1366__v1.png)
- **LARGE_TEXT:** [360x800](../../../design/screens/identity-household/F-039/F-039__LARGE_TEXT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-039/F-039__LARGE_TEXT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-039/F-039__LARGE_TEXT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-039/F-039__LARGE_TEXT__1024x1366__v1.png)

## F-041 — Thiết bị đang dùng tài khoản

- Direction: `Device Orbit`, high-fidelity Trust Layer với thiết bị hiện tại làm điểm neo và các thiết bị khác theo hoạt động gần đây.
- Source: `prototypes/identity-household/index.html?screen=F-041&state=<STATE_ID>&captureWidth=<WIDTH>`
- Render method: `STATIC_HTML_CHROME_HEADLESS`
- Coverage: 14 state áp dụng × 4 viewport = 56 PNG v1; `PERMISSION_REQUIRED` NOT APPLICABLE.
- Product boundary: không hiển thị TTL kỹ thuật, quota hoặc policy engine; Core API áp dụng OD-002/003 và FAM-003 là P0.
- Trust boundary: chỉ hiển thị khu vực gần đúng; không IP, GPS chính xác, raw integrity token hoặc raw risk. SUCCESS chỉ sau committed response; OFFLINE nói rõ chưa có thay đổi.
- Permission boundary: `ADULT_AUTHENTICATED` chỉ đọc/revoke thiết bị và phiên của chính account; backend deny-by-default theo `IH_DEVICE_*`/`IH_SESSION_*`.
- User-language gate: `PASSED` cho visible/accessibility copy trên 14 state; không có thuật ngữ code/vận hành hoặc ID nội bộ trên UI.
- Human visual approval: `PENDING`

### Visual evidence

- **DEFAULT:** [360x800](../../../design/screens/identity-household/F-041/F-041__DEFAULT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__DEFAULT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__DEFAULT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__DEFAULT__1024x1366__v1.png)
- **LOADING:** [360x800](../../../design/screens/identity-household/F-041/F-041__LOADING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__LOADING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__LOADING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__LOADING__1024x1366__v1.png)
- **EMPTY:** [360x800](../../../design/screens/identity-household/F-041/F-041__EMPTY__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__EMPTY__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__EMPTY__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__EMPTY__1024x1366__v1.png)
- **SUCCESS:** [360x800](../../../design/screens/identity-household/F-041/F-041__SUCCESS__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__SUCCESS__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__SUCCESS__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__SUCCESS__1024x1366__v1.png)
- **ERROR_RECOVERABLE:** [360x800](../../../design/screens/identity-household/F-041/F-041__ERROR_RECOVERABLE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__ERROR_RECOVERABLE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__ERROR_RECOVERABLE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__ERROR_RECOVERABLE__1024x1366__v1.png)
- **ERROR_BLOCKING:** [360x800](../../../design/screens/identity-household/F-041/F-041__ERROR_BLOCKING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__ERROR_BLOCKING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__ERROR_BLOCKING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__ERROR_BLOCKING__1024x1366__v1.png)
- **OFFLINE:** [360x800](../../../design/screens/identity-household/F-041/F-041__OFFLINE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__OFFLINE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__OFFLINE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__OFFLINE__1024x1366__v1.png)
- **PERMISSION_DENIED:** [360x800](../../../design/screens/identity-household/F-041/F-041__PERMISSION_DENIED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__PERMISSION_DENIED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__PERMISSION_DENIED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__PERMISSION_DENIED__1024x1366__v1.png)
- **SESSION_EXPIRED:** [360x800](../../../design/screens/identity-household/F-041/F-041__SESSION_EXPIRED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__SESSION_EXPIRED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__SESSION_EXPIRED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__SESSION_EXPIRED__1024x1366__v1.png)
- **READ_ONLY:** [360x800](../../../design/screens/identity-household/F-041/F-041__READ_ONLY__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__READ_ONLY__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__READ_ONLY__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__READ_ONLY__1024x1366__v1.png)
- **CONFIRMATION:** [360x800](../../../design/screens/identity-household/F-041/F-041__CONFIRMATION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__CONFIRMATION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__CONFIRMATION__1024x1366__v1.png)
- **DESTRUCTIVE_CONFIRMATION:** [360x800](../../../design/screens/identity-household/F-041/F-041__DESTRUCTIVE_CONFIRMATION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__DESTRUCTIVE_CONFIRMATION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__DESTRUCTIVE_CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__DESTRUCTIVE_CONFIRMATION__1024x1366__v1.png)
- **REDUCED_MOTION:** [360x800](../../../design/screens/identity-household/F-041/F-041__REDUCED_MOTION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__REDUCED_MOTION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__REDUCED_MOTION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__REDUCED_MOTION__1024x1366__v1.png)
- **LARGE_TEXT:** [360x800](../../../design/screens/identity-household/F-041/F-041__LARGE_TEXT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-041/F-041__LARGE_TEXT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-041/F-041__LARGE_TEXT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-041/F-041__LARGE_TEXT__1024x1366__v1.png)


## F-040 — Chọn hồ sơ trẻ người chăm sóc được xem

![F-040 DEFAULT 390×844](../../../design/screens/identity-household/F-040/F-040__DEFAULT__390x844__v1.png)

- Source: [dedicated prototype](../../../prototypes/identity-household/index.html?screen=F-040&state=DEFAULT&captureWidth=390)
- Requirement: [F-040](../../requirements/01_identity_household/screens/F-040.md)
- Render method: `STATIC_HTML_PLAYWRIGHT`
- Coverage: 13 applicable states × 4 viewports = 52 PNG
- Not applicable: `PERMISSION_REQUIRED`, `DESTRUCTIVE_CONFIRMATION`
- Human visual approval: `PENDING`

### Visual evidence

- **DEFAULT:** [360x800](../../../design/screens/identity-household/F-040/F-040__DEFAULT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__DEFAULT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__DEFAULT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__DEFAULT__1024x1366__v1.png)
- **LOADING:** [360x800](../../../design/screens/identity-household/F-040/F-040__LOADING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__LOADING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__LOADING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__LOADING__1024x1366__v1.png)
- **EMPTY:** [360x800](../../../design/screens/identity-household/F-040/F-040__EMPTY__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__EMPTY__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__EMPTY__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__EMPTY__1024x1366__v1.png)
- **SUCCESS:** [360x800](../../../design/screens/identity-household/F-040/F-040__SUCCESS__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__SUCCESS__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__SUCCESS__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__SUCCESS__1024x1366__v1.png)
- **ERROR_RECOVERABLE:** [360x800](../../../design/screens/identity-household/F-040/F-040__ERROR_RECOVERABLE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__ERROR_RECOVERABLE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__ERROR_RECOVERABLE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__ERROR_RECOVERABLE__1024x1366__v1.png)
- **ERROR_BLOCKING:** [360x800](../../../design/screens/identity-household/F-040/F-040__ERROR_BLOCKING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__ERROR_BLOCKING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__ERROR_BLOCKING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__ERROR_BLOCKING__1024x1366__v1.png)
- **OFFLINE:** [360x800](../../../design/screens/identity-household/F-040/F-040__OFFLINE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__OFFLINE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__OFFLINE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__OFFLINE__1024x1366__v1.png)
- **PERMISSION_DENIED:** [360x800](../../../design/screens/identity-household/F-040/F-040__PERMISSION_DENIED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__PERMISSION_DENIED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__PERMISSION_DENIED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__PERMISSION_DENIED__1024x1366__v1.png)
- **SESSION_EXPIRED:** [360x800](../../../design/screens/identity-household/F-040/F-040__SESSION_EXPIRED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__SESSION_EXPIRED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__SESSION_EXPIRED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__SESSION_EXPIRED__1024x1366__v1.png)
- **READ_ONLY:** [360x800](../../../design/screens/identity-household/F-040/F-040__READ_ONLY__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__READ_ONLY__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__READ_ONLY__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__READ_ONLY__1024x1366__v1.png)
- **CONFIRMATION:** [360x800](../../../design/screens/identity-household/F-040/F-040__CONFIRMATION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__CONFIRMATION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__CONFIRMATION__1024x1366__v1.png)
- **REDUCED_MOTION:** [360x800](../../../design/screens/identity-household/F-040/F-040__REDUCED_MOTION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__REDUCED_MOTION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__REDUCED_MOTION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__REDUCED_MOTION__1024x1366__v1.png)
- **LARGE_TEXT:** [360x800](../../../design/screens/identity-household/F-040/F-040__LARGE_TEXT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-040/F-040__LARGE_TEXT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-040/F-040__LARGE_TEXT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-040/F-040__LARGE_TEXT__1024x1366__v1.png)


| Screen | Name | Use Case | Requirement | Prototype | Render | Human approval |
|---|---|---|---|---|---|---|
| F-001 | Khởi động ứng dụng và kiểm tra phiên | UC-FAM-001 | [Requirement](../../requirements/01_identity_household/screens/F-001.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-001&state=DEFAULT) | 40 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-003 | Đăng nhập hoặc đăng ký người lớn | UC-FAM-001 | [Requirement](../../requirements/01_identity_household/screens/F-003.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-003&state=DEFAULT&variant=spatial) | 32 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-004 | Đăng ký hoặc xác thực bằng Passkey | UC-FAM-001;UC-SEC-001 | [Requirement](../../requirements/01_identity_household/screens/F-004.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-004&state=DEFAULT) | 48 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-005 | Xác minh Email OTP fallback | UC-FAM-001 | [Requirement](../../requirements/01_identity_household/screens/F-005.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-005&state=DEFAULT) | 32 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-006 | Khôi phục tài khoản người lớn | UC-FAM-001 | [Requirement](../../requirements/01_identity_household/screens/F-006.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-006&state=DEFAULT) | 40 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-053 | Xác thực tăng cường cho hành động nhạy cảm | UC-FAM-001;UC-SEC-001 | [Requirement](../../requirements/01_identity_household/screens/F-053.md) | [Flutter source](../../../apps/family_mobile/lib/features/identity/recent_authentication/presentation/recent_authentication_screen.dart) | 48 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-007 | Đồng thuận và dữ liệu tối thiểu | UC-FAM-002;UC-PRIV-001 | [Requirement](../../requirements/01_identity_household/screens/F-007.md) | [Flutter source](../../../apps/family_mobile/lib/features/household/data_transparency/presentation/data_transparency_screen.dart) | 44 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-008 | Tạo Household | UC-FAM-002 | [Requirement](../../requirements/01_identity_household/screens/F-008.md) | [Flutter source](../../../apps/family_mobile/lib/features/household/household_creation/presentation/household_creation_screen.dart) | 40 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-038 | Tạo và gửi lời mời thành viên | UC-FAM-002 | [Requirement](../../requirements/01_identity_household/screens/F-038.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-038&state=DEFAULT&captureWidth=390) | 44 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-009 | Xem chấp nhận hoặc từ chối lời mời | UC-FAM-002 | [Requirement](../../requirements/01_identity_household/screens/F-009.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-009&state=DEFAULT&captureWidth=390) | 48 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-037 | Danh sách thành viên và lời mời đang chờ | UC-FAM-002 | [Requirement](../../requirements/01_identity_household/screens/F-037.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-037&state=DEFAULT&captureWidth=390) | 48 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-039 | Chi tiết thành viên, thay đổi quyền hoặc thu hồi | UC-FAM-002 | [Requirement](../../requirements/01_identity_household/screens/F-039.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-039&state=DEFAULT&captureWidth=390) | 56 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-040 | Chọn hồ sơ trẻ người chăm sóc được xem | UC-FAM-002 | [Requirement](../../requirements/01_identity_household/screens/F-040.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-040&state=DEFAULT&captureWidth=390) | 52 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-010 | Tạo ChildProfile tối thiểu | UC-FAM-002 | [Requirement](../../requirements/01_identity_household/screens/F-010.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-010&state=DEFAULT&captureWidth=390) | 44 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-054 | Xem sửa hoặc lưu trữ ChildProfile | UC-FAM-002 | [Requirement](../../requirements/01_identity_household/screens/F-054.md) | [Flutter source](../../../apps/family_mobile/lib/features/household/child_profile_management/presentation/child_profile_management_screen.dart) | 52 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-041 | Thiết bị đang dùng tài khoản | UC-FAM-003;UC-SEC-001 | [Requirement](../../requirements/01_identity_household/screens/F-041.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-041&state=DEFAULT&captureWidth=390) | 56 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-042 | Chi tiết thiết bị phiên và thu hồi | UC-FAM-003;UC-SEC-001 | [Requirement](../../requirements/01_identity_household/screens/F-042.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-042&state=DEFAULT&captureWidth=390) | 52 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-043 | Quản lý Passkey MFA và yếu tố khôi phục | UC-FAM-001;UC-SEC-001 | [Requirement](../../requirements/01_identity_household/screens/F-043.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-043&state=DEFAULT&captureWidth=390) | 60 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-044 | Cảnh báo bảo mật | UC-FAM-003;UC-SEC-001 | [Requirement](../../requirements/01_identity_household/screens/F-044.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-044&state=DEFAULT&captureWidth=390) | 52 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-055 | Cấu hình hoặc thoát Shared Household Device Mode | UC-FAM-002;UC-FAM-003 | [Requirement](../../requirements/01_identity_household/screens/F-055.md) | [Flutter source](../../../apps/family_mobile/lib/features/identity/shared_device_mode/presentation/shared_device_mode_screen.dart) | 56 PNG / PENDING_HUMAN_REVIEW | PENDING |
| F-051 | Cài đặt accessibility thông báo và data saver | UC-FAM-001 | [Requirement](../../requirements/01_identity_household/screens/F-051.md) | [Prototype](../../../prototypes/identity-household/index.html?screen=F-051&state=DEFAULT&captureWidth=390) | 52 PNG / PENDING_HUMAN_REVIEW | PENDING |

## Implementation-pending evidence

`F-054` có 52 candidate/13 state và `F-055` có 56 candidate/14 state tại bốn
viewport. `OD-076` đã resolve `ODG-016`; F-055 có production adapter/controller/
route và contract 1.2. Các provider/deployment boundary và human visual approval
được theo dõi riêng. Mọi candidate vẫn chưa phải human-approved baseline.

## Review gate

A human reviewer must inspect real PNG renders sau khi từng screen có dedicated renderer. Tooling chung hoặc trang metadata fail-closed không tạo visual evidence; rendering cũng không tự động phê duyệt baseline.

<!-- SECURITY_SETTINGS_F042_F051_BEGIN -->
## F-042 — Chi tiết thiết bị phiên và thu hồi

![F-042 DEFAULT 390×844](../../../design/screens/identity-household/F-042/F-042__DEFAULT__390x844__v1.png)

- [Requirement](../../requirements/01_identity_household/screens/F-042.md) · [Prototype](../../../prototypes/identity-household/index.html?screen=F-042&state=DEFAULT&captureWidth=390) · [Manifest](../../../design/screens/identity-household/F-042/screen-manifest.json)
- Coverage: 13 state × 4 viewport = 52 PNG; NOT APPLICABLE: EMPTY, PERMISSION_REQUIRED.
- Human visual approval: `PENDING`.

- **DEFAULT:** [360x800](../../../design/screens/identity-household/F-042/F-042__DEFAULT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__DEFAULT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__DEFAULT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__DEFAULT__1024x1366__v1.png)
- **LOADING:** [360x800](../../../design/screens/identity-household/F-042/F-042__LOADING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__LOADING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__LOADING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__LOADING__1024x1366__v1.png)
- **SUCCESS:** [360x800](../../../design/screens/identity-household/F-042/F-042__SUCCESS__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__SUCCESS__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__SUCCESS__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__SUCCESS__1024x1366__v1.png)
- **ERROR_RECOVERABLE:** [360x800](../../../design/screens/identity-household/F-042/F-042__ERROR_RECOVERABLE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__ERROR_RECOVERABLE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__ERROR_RECOVERABLE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__ERROR_RECOVERABLE__1024x1366__v1.png)
- **ERROR_BLOCKING:** [360x800](../../../design/screens/identity-household/F-042/F-042__ERROR_BLOCKING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__ERROR_BLOCKING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__ERROR_BLOCKING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__ERROR_BLOCKING__1024x1366__v1.png)
- **OFFLINE:** [360x800](../../../design/screens/identity-household/F-042/F-042__OFFLINE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__OFFLINE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__OFFLINE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__OFFLINE__1024x1366__v1.png)
- **PERMISSION_DENIED:** [360x800](../../../design/screens/identity-household/F-042/F-042__PERMISSION_DENIED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__PERMISSION_DENIED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__PERMISSION_DENIED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__PERMISSION_DENIED__1024x1366__v1.png)
- **SESSION_EXPIRED:** [360x800](../../../design/screens/identity-household/F-042/F-042__SESSION_EXPIRED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__SESSION_EXPIRED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__SESSION_EXPIRED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__SESSION_EXPIRED__1024x1366__v1.png)
- **READ_ONLY:** [360x800](../../../design/screens/identity-household/F-042/F-042__READ_ONLY__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__READ_ONLY__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__READ_ONLY__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__READ_ONLY__1024x1366__v1.png)
- **CONFIRMATION:** [360x800](../../../design/screens/identity-household/F-042/F-042__CONFIRMATION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__CONFIRMATION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__CONFIRMATION__1024x1366__v1.png)
- **DESTRUCTIVE_CONFIRMATION:** [360x800](../../../design/screens/identity-household/F-042/F-042__DESTRUCTIVE_CONFIRMATION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__DESTRUCTIVE_CONFIRMATION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__DESTRUCTIVE_CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__DESTRUCTIVE_CONFIRMATION__1024x1366__v1.png)
- **REDUCED_MOTION:** [360x800](../../../design/screens/identity-household/F-042/F-042__REDUCED_MOTION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__REDUCED_MOTION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__REDUCED_MOTION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__REDUCED_MOTION__1024x1366__v1.png)
- **LARGE_TEXT:** [360x800](../../../design/screens/identity-household/F-042/F-042__LARGE_TEXT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-042/F-042__LARGE_TEXT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-042/F-042__LARGE_TEXT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-042/F-042__LARGE_TEXT__1024x1366__v1.png)

## F-043 — Quản lý Passkey MFA và yếu tố khôi phục

![F-043 DEFAULT 390×844](../../../design/screens/identity-household/F-043/F-043__DEFAULT__390x844__v1.png)

- [Requirement](../../requirements/01_identity_household/screens/F-043.md) · [Prototype](../../../prototypes/identity-household/index.html?screen=F-043&state=DEFAULT&captureWidth=390) · [Manifest](../../../design/screens/identity-household/F-043/screen-manifest.json)
- Coverage: 15 state × 4 viewport = 60 PNG; NOT APPLICABLE: không có.
- Human visual approval: `PENDING`.

- **DEFAULT:** [360x800](../../../design/screens/identity-household/F-043/F-043__DEFAULT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__DEFAULT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__DEFAULT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__DEFAULT__1024x1366__v1.png)
- **LOADING:** [360x800](../../../design/screens/identity-household/F-043/F-043__LOADING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__LOADING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__LOADING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__LOADING__1024x1366__v1.png)
- **EMPTY:** [360x800](../../../design/screens/identity-household/F-043/F-043__EMPTY__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__EMPTY__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__EMPTY__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__EMPTY__1024x1366__v1.png)
- **SUCCESS:** [360x800](../../../design/screens/identity-household/F-043/F-043__SUCCESS__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__SUCCESS__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__SUCCESS__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__SUCCESS__1024x1366__v1.png)
- **ERROR_RECOVERABLE:** [360x800](../../../design/screens/identity-household/F-043/F-043__ERROR_RECOVERABLE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__ERROR_RECOVERABLE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__ERROR_RECOVERABLE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__ERROR_RECOVERABLE__1024x1366__v1.png)
- **ERROR_BLOCKING:** [360x800](../../../design/screens/identity-household/F-043/F-043__ERROR_BLOCKING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__ERROR_BLOCKING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__ERROR_BLOCKING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__ERROR_BLOCKING__1024x1366__v1.png)
- **OFFLINE:** [360x800](../../../design/screens/identity-household/F-043/F-043__OFFLINE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__OFFLINE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__OFFLINE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__OFFLINE__1024x1366__v1.png)
- **PERMISSION_REQUIRED:** [360x800](../../../design/screens/identity-household/F-043/F-043__PERMISSION_REQUIRED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__PERMISSION_REQUIRED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__PERMISSION_REQUIRED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__PERMISSION_REQUIRED__1024x1366__v1.png)
- **PERMISSION_DENIED:** [360x800](../../../design/screens/identity-household/F-043/F-043__PERMISSION_DENIED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__PERMISSION_DENIED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__PERMISSION_DENIED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__PERMISSION_DENIED__1024x1366__v1.png)
- **SESSION_EXPIRED:** [360x800](../../../design/screens/identity-household/F-043/F-043__SESSION_EXPIRED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__SESSION_EXPIRED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__SESSION_EXPIRED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__SESSION_EXPIRED__1024x1366__v1.png)
- **READ_ONLY:** [360x800](../../../design/screens/identity-household/F-043/F-043__READ_ONLY__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__READ_ONLY__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__READ_ONLY__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__READ_ONLY__1024x1366__v1.png)
- **CONFIRMATION:** [360x800](../../../design/screens/identity-household/F-043/F-043__CONFIRMATION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__CONFIRMATION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__CONFIRMATION__1024x1366__v1.png)
- **DESTRUCTIVE_CONFIRMATION:** [360x800](../../../design/screens/identity-household/F-043/F-043__DESTRUCTIVE_CONFIRMATION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__DESTRUCTIVE_CONFIRMATION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__DESTRUCTIVE_CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__DESTRUCTIVE_CONFIRMATION__1024x1366__v1.png)
- **REDUCED_MOTION:** [360x800](../../../design/screens/identity-household/F-043/F-043__REDUCED_MOTION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__REDUCED_MOTION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__REDUCED_MOTION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__REDUCED_MOTION__1024x1366__v1.png)
- **LARGE_TEXT:** [360x800](../../../design/screens/identity-household/F-043/F-043__LARGE_TEXT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-043/F-043__LARGE_TEXT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-043/F-043__LARGE_TEXT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-043/F-043__LARGE_TEXT__1024x1366__v1.png)

## F-044 — Cảnh báo bảo mật

![F-044 DEFAULT 390×844](../../../design/screens/identity-household/F-044/F-044__DEFAULT__390x844__v1.png)

- [Requirement](../../requirements/01_identity_household/screens/F-044.md) · [Prototype](../../../prototypes/identity-household/index.html?screen=F-044&state=DEFAULT&captureWidth=390) · [Manifest](../../../design/screens/identity-household/F-044/screen-manifest.json)
- Coverage: 13 state × 4 viewport = 52 PNG; NOT APPLICABLE: PERMISSION_REQUIRED, DESTRUCTIVE_CONFIRMATION.
- Human visual approval: `PENDING`.

- **DEFAULT:** [360x800](../../../design/screens/identity-household/F-044/F-044__DEFAULT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__DEFAULT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__DEFAULT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__DEFAULT__1024x1366__v1.png)
- **LOADING:** [360x800](../../../design/screens/identity-household/F-044/F-044__LOADING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__LOADING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__LOADING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__LOADING__1024x1366__v1.png)
- **EMPTY:** [360x800](../../../design/screens/identity-household/F-044/F-044__EMPTY__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__EMPTY__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__EMPTY__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__EMPTY__1024x1366__v1.png)
- **SUCCESS:** [360x800](../../../design/screens/identity-household/F-044/F-044__SUCCESS__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__SUCCESS__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__SUCCESS__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__SUCCESS__1024x1366__v1.png)
- **ERROR_RECOVERABLE:** [360x800](../../../design/screens/identity-household/F-044/F-044__ERROR_RECOVERABLE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__ERROR_RECOVERABLE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__ERROR_RECOVERABLE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__ERROR_RECOVERABLE__1024x1366__v1.png)
- **ERROR_BLOCKING:** [360x800](../../../design/screens/identity-household/F-044/F-044__ERROR_BLOCKING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__ERROR_BLOCKING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__ERROR_BLOCKING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__ERROR_BLOCKING__1024x1366__v1.png)
- **OFFLINE:** [360x800](../../../design/screens/identity-household/F-044/F-044__OFFLINE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__OFFLINE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__OFFLINE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__OFFLINE__1024x1366__v1.png)
- **PERMISSION_DENIED:** [360x800](../../../design/screens/identity-household/F-044/F-044__PERMISSION_DENIED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__PERMISSION_DENIED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__PERMISSION_DENIED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__PERMISSION_DENIED__1024x1366__v1.png)
- **SESSION_EXPIRED:** [360x800](../../../design/screens/identity-household/F-044/F-044__SESSION_EXPIRED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__SESSION_EXPIRED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__SESSION_EXPIRED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__SESSION_EXPIRED__1024x1366__v1.png)
- **READ_ONLY:** [360x800](../../../design/screens/identity-household/F-044/F-044__READ_ONLY__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__READ_ONLY__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__READ_ONLY__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__READ_ONLY__1024x1366__v1.png)
- **CONFIRMATION:** [360x800](../../../design/screens/identity-household/F-044/F-044__CONFIRMATION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__CONFIRMATION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__CONFIRMATION__1024x1366__v1.png)
- **REDUCED_MOTION:** [360x800](../../../design/screens/identity-household/F-044/F-044__REDUCED_MOTION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__REDUCED_MOTION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__REDUCED_MOTION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__REDUCED_MOTION__1024x1366__v1.png)
- **LARGE_TEXT:** [360x800](../../../design/screens/identity-household/F-044/F-044__LARGE_TEXT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-044/F-044__LARGE_TEXT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-044/F-044__LARGE_TEXT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-044/F-044__LARGE_TEXT__1024x1366__v1.png)

## F-051 — Cài đặt accessibility thông báo và data saver

![F-051 DEFAULT 390×844](../../../design/screens/identity-household/F-051/F-051__DEFAULT__390x844__v1.png)

- [Requirement](../../requirements/01_identity_household/screens/F-051.md) · [Prototype](../../../prototypes/identity-household/index.html?screen=F-051&state=DEFAULT&captureWidth=390) · [Manifest](../../../design/screens/identity-household/F-051/screen-manifest.json)
- Coverage: 13 state × 4 viewport = 52 PNG; NOT APPLICABLE: EMPTY, DESTRUCTIVE_CONFIRMATION.
- Human visual approval: `PENDING`.

- **DEFAULT:** [360x800](../../../design/screens/identity-household/F-051/F-051__DEFAULT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__DEFAULT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__DEFAULT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__DEFAULT__1024x1366__v1.png)
- **LOADING:** [360x800](../../../design/screens/identity-household/F-051/F-051__LOADING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__LOADING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__LOADING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__LOADING__1024x1366__v1.png)
- **SUCCESS:** [360x800](../../../design/screens/identity-household/F-051/F-051__SUCCESS__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__SUCCESS__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__SUCCESS__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__SUCCESS__1024x1366__v1.png)
- **ERROR_RECOVERABLE:** [360x800](../../../design/screens/identity-household/F-051/F-051__ERROR_RECOVERABLE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__ERROR_RECOVERABLE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__ERROR_RECOVERABLE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__ERROR_RECOVERABLE__1024x1366__v1.png)
- **ERROR_BLOCKING:** [360x800](../../../design/screens/identity-household/F-051/F-051__ERROR_BLOCKING__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__ERROR_BLOCKING__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__ERROR_BLOCKING__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__ERROR_BLOCKING__1024x1366__v1.png)
- **OFFLINE:** [360x800](../../../design/screens/identity-household/F-051/F-051__OFFLINE__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__OFFLINE__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__OFFLINE__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__OFFLINE__1024x1366__v1.png)
- **PERMISSION_REQUIRED:** [360x800](../../../design/screens/identity-household/F-051/F-051__PERMISSION_REQUIRED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__PERMISSION_REQUIRED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__PERMISSION_REQUIRED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__PERMISSION_REQUIRED__1024x1366__v1.png)
- **PERMISSION_DENIED:** [360x800](../../../design/screens/identity-household/F-051/F-051__PERMISSION_DENIED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__PERMISSION_DENIED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__PERMISSION_DENIED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__PERMISSION_DENIED__1024x1366__v1.png)
- **SESSION_EXPIRED:** [360x800](../../../design/screens/identity-household/F-051/F-051__SESSION_EXPIRED__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__SESSION_EXPIRED__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__SESSION_EXPIRED__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__SESSION_EXPIRED__1024x1366__v1.png)
- **READ_ONLY:** [360x800](../../../design/screens/identity-household/F-051/F-051__READ_ONLY__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__READ_ONLY__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__READ_ONLY__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__READ_ONLY__1024x1366__v1.png)
- **CONFIRMATION:** [360x800](../../../design/screens/identity-household/F-051/F-051__CONFIRMATION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__CONFIRMATION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__CONFIRMATION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__CONFIRMATION__1024x1366__v1.png)
- **REDUCED_MOTION:** [360x800](../../../design/screens/identity-household/F-051/F-051__REDUCED_MOTION__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__REDUCED_MOTION__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__REDUCED_MOTION__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__REDUCED_MOTION__1024x1366__v1.png)
- **LARGE_TEXT:** [360x800](../../../design/screens/identity-household/F-051/F-051__LARGE_TEXT__360x800__v1.png) · [390x844](../../../design/screens/identity-household/F-051/F-051__LARGE_TEXT__390x844__v1.png) · [430x932](../../../design/screens/identity-household/F-051/F-051__LARGE_TEXT__430x932__v1.png) · [1024x1366](../../../design/screens/identity-household/F-051/F-051__LARGE_TEXT__1024x1366__v1.png)
<!-- SECURITY_SETTINGS_F042_F051_END -->
