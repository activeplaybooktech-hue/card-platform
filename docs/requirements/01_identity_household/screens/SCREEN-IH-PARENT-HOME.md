# SCREEN-IH-PARENT-HOME — Không gian gia đình

Status: `IMPLEMENTED_PENDING_CANONICAL_ID_AND_FINAL_VISUAL_REVIEW`

## 1. SCREEN ID VÀ METADATA

| Thuộc tính | Giá trị |
|---|---|
| Screen ID | `SCREEN-IH-PARENT-HOME` |
| Authority | `PROVISIONAL_PENDING_ODG_009` — catalogue đã xác nhận namespace `F-*`; màn tổng hợp này chưa được Product Owner cấp một `F-*` canonical |
| Module | `MOD-IAM` |
| Plane / layer | `PARENT` / `TRUST` |
| Actor | Người lớn đã xác thực: Owner, Co-admin hoặc Caregiver |
| Use case | `UC-FAM-001`; `UC-FAM-002`; `UC-FAM-003` |
| Business rule | `BR-IAM-001`; `BR-IAM-002`; `BR-IAM-004`; `BR-IAM-007`; `BR-IAM-008`; `BR-SEC-001`; `BR-OBS-002` |
| Implementation | `apps/family_mobile/lib/features/household/parent_home/` |
| Route | Parent root sau khi hoàn tất F-008 hoặc đăng nhập thành công |
| Design direction | Editorial Family Hub, Active Playbook Calm Wonder, “Tin cậy trước, kỳ diệu sau” |

## 2. SCREEN PURPOSE

Cho người lớn một điểm vào ngắn và bình tĩnh để:

1. nhìn thấy hồ sơ trẻ nổi bật;
2. biết care circle đang có bao nhiêu người và lời mời đang chờ;
3. đi tới quản lý gia đình, thiết bị/đăng nhập hoặc cài đặt.

Màn không phải feed học, không chứa thương mại và không tự khởi động phiên chơi.

## 3. ACTOR

- Owner và Co-admin: xem projection Household được backend cho phép và mở các màn quản lý tương ứng.
- Caregiver: chỉ xem phần projection và ChildProfile nằm trong scope đã được backend cấp.
- ChildProfile không phải actor, không có credential và không có phiên đăng nhập riêng.
- Actor chưa xác thực hoặc hết hạn đăng nhập không được thấy tên Household, tên hồ sơ trẻ hoặc số lượng thành viên.

## 4. ENTRY POINT

- Sau F-008 khi người dùng chọn `Tiếp tục`.
- Sau đăng nhập/recovery hoàn tất và app xác nhận Adult account.
- Khi quay lại từ F-010, F-037, F-041, F-051 hoặc F-054.
- Deep link trực tiếp chỉ hợp lệ sau auth guard; không nhận `familyId`, `accountId` hoặc `childProfileId` từ URL công khai.

## 5. EXIT POINT

- Hồ sơ trẻ hiện có → F-054.
- Chưa có hồ sơ trẻ → F-010.
- Gia đình → F-037.
- Thiết bị và đăng nhập → F-041.
- Cài đặt → F-051.
- Hết hạn đăng nhập → F-003.
- Không có Household → F-007/F-008 theo luồng tạo Household đã duyệt.

Thoát màn không phát business command và không thay đổi dữ liệu.

## 6. PRIMARY CTA

- Có ChildProfile: `Xem hồ sơ của bé`.
- Không có ChildProfile: `Tạo hồ sơ cho bé`.
- Đây là hành động chính duy nhất trong hero.
- CTA bị loại bỏ hoặc vô hiệu hóa khi projection không được phép dùng để ghi.
- Navigation truyền typed in-memory context; không đưa identifier nhạy cảm vào URL.

### User-facing language gate

- Copy dùng tiếng Việt đời thường; không hiển thị role code, state ID, API, token, scope, session hoặc marker Owner Decision.
- Age band hiển thị đúng contract `48–59 tháng`; prototype direction từng dùng `5–7 tuổi` chỉ là concept và đã được sửa trước implementation.
- `ChildProfile` được gọi là `hồ sơ của bé`; không nói hoặc ám chỉ trẻ có tài khoản đăng nhập.

## 7. SECONDARY ACTIONS

| Action | Điều kiện | Kết quả |
|---|---|---|
| Trợ giúp | Luôn khả dụng | Mở bề mặt trợ giúp, không có side effect |
| Gia đình | Projection hợp lệ | Mở F-037 với context opaque đã xác thực |
| Thiết bị và đăng nhập | Projection hợp lệ | Mở F-041; backend tiếp tục là enforcement point |
| Cài đặt | Projection hợp lệ | Mở F-051 |
| Thử lại | Lỗi tạm thời/offline không có cache | Đọc lại projection |
| Đăng nhập lại | Auth hết hạn | Mở F-003; dữ liệu được ẩn trước khi điều hướng |

## 8. BACKEND AUTHORIZATION

- `GET /v1/me` xác nhận Adult account.
- `GET /v1/me/families` trả tối đa năm Household membership.
- `GET /v1/families/{familyId}/directory` trả projection thành viên/lời mời đã được authorize.
- `GET /v1/families/{familyId}/child-profiles` chỉ trả ChildProfile actor được xem.
- Mobile chỉ gọi Core API, dùng bearer credential và `X-Correlation-ID`; không gọi PostgREST/provider trực tiếp.
- Nếu có nhiều Household mà chưa có active-Household contract, adapter fail closed bằng `familySelectionRequired`; không tự chọn Household đầu tiên.
- UI visibility không cấp quyền. Mọi màn downstream tiếp tục kiểm tra auth, membership, role, scope và version tại backend.

## 9. DATA READ/WRITE

| Data | Quyền | Trường dùng trên UI | Retention/telemetry |
|---|---|---|---|
| Adult projection | READ | opaque account ID, trạng thái | Không hiển thị/log identifier |
| Household membership | READ | opaque family ID, display name tùy chọn, role | Không dùng client role làm authorization |
| Directory projection | READ | member count, pending invitation count, `can_invite` | Không đọc email/token của lời mời |
| ChildProfile collection | READ | opaque ID, nickname tùy chọn, age band, language mode, version | Không đọc DOB chính xác, ảnh, giọng nói hoặc free text |
| Navigation context | Client-local | opaque IDs/version cần cho route typed | Không ghi URL/analytics |

Màn không ghi business data. Thời điểm cập nhật chỉ phục vụ stale/offline behavior.

## 10. BUSINESS RULES

| Rule | Cách áp dụng |
|---|---|
| `BR-IAM-001` | Chỉ Adult account đã xác thực vào Parent Home |
| `BR-IAM-002` | ChildProfile không có auth account/credential |
| `BR-IAM-004` | Role và resource scope đến từ authorized projection |
| `BR-IAM-007` | Chỉ hiển thị nickname, age band và language mode tối thiểu |
| `BR-IAM-008` | Không quảng cáo hoặc profiling hành vi từ dữ liệu trẻ |
| `BR-SEC-001` | Least privilege và fail closed |
| `BR-OBS-002` | Telemetry không chứa PII, raw child data hoặc opaque resource ID |

## 11. ERROR MAPPING

| Trigger | State | Copy/recovery |
|---|---|---|
| Không có Household | `EMPTY` | Giải thích và mở luồng tạo Household |
| Offline có cache | `OFFLINE` | Hiển thị bản đã lưu; chặn các entry có thể dẫn tới write |
| Offline không cache | `OFFLINE` | Không hiển thị dữ liệu; cho thử lại |
| Timeout/502/504 | `ERROR_RECOVERABLE` | Cho thử lại |
| Projection sai schema hoặc nhiều Household chưa chọn | `ERROR_BLOCKING` | Ẩn dữ liệu; không tự suy đoán |
| 403 | `PERMISSION_DENIED` | Ẩn Household/ChildProfile |
| 401 | `SESSION_EXPIRED` | Ẩn dữ liệu và cho đăng nhập lại |
| Read-only projection | `READ_ONLY` | Chỉ giữ navigation đọc được backend cho phép |

## 12. TELEMETRY

Event/breadcrumb màn hình chỉ dùng allowlist:

- `screen`: Parent Home;
- `outcome`: loading/content/empty/offline/denied/expired/failed;
- `reason`: nhóm lý do không chứa chi tiết provider;
- `group`: identity/household/device.

Cấm account ID, family ID, child ID, nickname, display name, email, token, giá trị nhận diện yêu cầu và raw API body.

## 13. RESPONSIVE RULES

- Viewport shell/gradient phủ toàn bộ cửa sổ; content rail không tạo phone canvas giữa tablet.
- Compact `<600`: một cột, padding token, hero và nhóm quản lý xếp dọc.
- Medium `600–839`: một cột rộng hơn; không hard-code vị trí header/CTA.
- Expanded `840–1199`: story ở trái, management card ở phải.
- Large `>=1200`: giữ hai cột trong max-width rail để giảm quãng mắt; nền tiếp tục phủ toàn viewport.
- Kiểm tra bắt buộc: `320`, `360`, `390`, `430`, `599/600`, `839/840`, `1024`, `1200`, tablet dọc, cửa sổ rộng-ngắn, 200% text và reduced motion.
- Vertical scroll duy nhất; không horizontal scroll, không clipping CTA.
- Header dùng flex/constraints; logo và Trợ giúp không dùng tọa độ cố định.

## 14. COMPONENT INVENTORY

| Component | Nguồn | Vai trò |
|---|---|---|
| `ApParentHomeShell` | `ap_design_system` | Full-window gradient, SafeArea, adaptive content rail |
| `ApParentHomeHeader` | `ap_design_system` | Logo chính thức và Trợ giúp, có reflow |
| Introduction | feature widget | Kicker, title, explanatory copy |
| Child spotlight | feature widget | Một hồ sơ trẻ nổi bật và primary CTA |
| Care-circle summary | feature widget | Member count và pending invite count bằng text |
| Management card/row | feature widget | Ba entry group, touch target và semantic label |
| Common state views | `ap_design_system` | Loading/empty/offline/error/permission/session/read-only |
| `ApStateTransition` | `ap_motion` | Chuyển state; về zero duration khi reduced motion |

Logo dùng duy nhất `design/brand/active-playbook-lockup-horizontal.png`, không vẽ lại hoặc recolor.

## 15. STATE MATRIX

| State | Applicability | Lý do / behavior |
|---|---|---|
| DEFAULT | APPLICABLE | Authorized projection ổn định |
| LOADING | APPLICABLE | Bốn Core API read được compose bất đồng bộ |
| EMPTY | APPLICABLE | Adult chưa có Household hoặc Household chưa có ChildProfile |
| SUCCESS | NOT APPLICABLE | Màn read/navigation không có command commit |
| ERROR_RECOVERABLE | APPLICABLE | Timeout/unavailable tạm thời |
| ERROR_BLOCKING | APPLICABLE | Projection không đáng tin hoặc active Household chưa xác định |
| OFFLINE | APPLICABLE | Có hoặc không có last-known cache |
| PERMISSION_REQUIRED | NOT APPLICABLE | Màn không yêu cầu quyền OS |
| PERMISSION_DENIED | APPLICABLE | Backend từ chối actor/resource |
| SESSION_EXPIRED | APPLICABLE | Adult auth hết hạn |
| READ_ONLY | APPLICABLE | Caregiver/last-known projection chỉ cho phép đọc |
| CONFIRMATION | NOT APPLICABLE | Không có command |
| DESTRUCTIVE_CONFIRMATION | NOT APPLICABLE | Không có destructive action |
| REDUCED_MOTION | APPLICABLE | Giữ nghĩa và hành động, bỏ chuyển động không thiết yếu |
| LARGE_TEXT | APPLICABLE | Reflow ở 200%, mọi nội dung vẫn tới được bằng cuộn |

## EMOTIONAL AND TRUST DESIGN

### Desired emotional state

Phụ huynh cảm thấy bình tĩnh, có định hướng và biết rõ khu vực nào dành cho hồ sơ trẻ, người chăm sóc và bảo mật.

### Primary perceived risk

Nhìn nhầm dữ liệu của Household khác; nghĩ trẻ có tài khoản riêng; hoặc tưởng một thao tác quản lý đã hoàn tất khi chỉ mới điều hướng.

### Trust evidence

Projection đến từ Core API, error state ẩn dữ liệu, offline state nói rõ giới hạn, care-circle count tách khỏi lời mời đang chờ và copy nói rõ trẻ không cần tài khoản riêng.

### Cognitive-load budget

Hai vùng nội dung, một CTA chính và ba entry quản lý. Không feed, badge thành tích hoặc promotion.

### Autonomy

Người dùng có thể dừng, mở Trợ giúp hoặc chọn đúng nhóm cần quản lý; không auto-navigation và không autoplay.

### Competence

Tiêu đề rõ, summary ngắn và mỗi row mô tả kết quả trước khi người dùng chạm.

### Relatedness

Ngôn ngữ dùng “gia đình”, “người cùng chăm sóc”, “hồ sơ của bé”; không dùng thuật ngữ vận hành.

### Delight moment

Chỉ dùng vòng visual nhẹ quanh avatar chữ cái và gradient nền; không mascot hoặc motion tranh chú ý với Trust Layer.

### Ethical conversion

Không commerce, paywall, urgency, scarcity, dark pattern hoặc analytics opt-in.

### Child safety

Không child credential, DOB chính xác, ảnh, giọng nói, quảng cáo, score, ranking, diagnosis, autoplay hoặc infinite feed.

### Exit feeling

Người dùng biết mình đang đi tới đúng nhóm quản lý và không có thay đổi nào xảy ra chỉ vì rời Parent Home.

## 17. VISUAL DESIGN EVIDENCE

Direction prototype đã được Product Owner chọn để triển khai ngày `2026-07-29`. Flutter candidates được render từ widget production và vẫn chờ human parity review trước khi thành visual-regression baseline.

![Parent Home 390×844](../../../../apps/family_mobile/test/goldens/pending/identity_household/SCREEN-IH-PARENT-HOME__DEFAULT__390x844__v1.png)

![Parent Home 1024×1366](../../../../apps/family_mobile/test/goldens/pending/identity_household/SCREEN-IH-PARENT-HOME__DEFAULT__1024x1366__v1.png)

| State group | Viewports | Source | Render method | Evidence |
|---|---|---|---|---|
| DEFAULT, LOADING, EMPTY | 390×844; 430×932; 1024×1366; 1440×900 | `parent_home_screen.dart` + `parent_home_golden_test.dart` | `FLUTTER_GOLDEN` | `apps/family_mobile/test/goldens/pending/identity_household/SCREEN-IH-PARENT-HOME__<STATE>__<VIEWPORT>__v1.png` |
| ERROR_RECOVERABLE, ERROR_BLOCKING, OFFLINE | Cùng bốn viewport | Cùng source | `FLUTTER_GOLDEN` | Cùng pattern |
| PERMISSION_DENIED, SESSION_EXPIRED, READ_ONLY | Cùng bốn viewport | Cùng source | `FLUTTER_GOLDEN` | Cùng pattern |
| REDUCED_MOTION, LARGE_TEXT | Cùng bốn viewport | Cùng source | `FLUTTER_GOLDEN` | Cùng pattern |

## 18. ACCESSIBILITY ACCEPTANCE

- [x] Be Vietnam Pro được load từ local asset; không runtime download.
- [x] Text/hình thức phân cấp không chỉ dựa vào màu.
- [x] Touch target dùng button/row theo design-system minimum.
- [x] Header có semantic logo label và Trợ giúp.
- [x] Protected states không expose Household/ChildProfile.
- [x] 200% text không overflow và management vẫn reachable.
- [x] Reduced Motion giữ nguyên nghĩa/action.
- [x] Breakpoint `599/600`, `839/840`, tablet và wide-short được widget test.
- [x] Visible-copy gate không chứa thuật ngữ code/vận hành.
- [ ] Manual screen-reader/switch-control review trên thiết bị thật.

## 19. HUMAN VISUAL APPROVAL

- Approval authority: `HUMAN_ONLY`.
- Editorial direction: Product Owner approved in this Codex task on `2026-07-29` by replying `ok triển khai màn code`.
- Approved direction evidence: four files under `design/screens/identity-household/SCREEN-IH-PARENT-HOME/_direction-review/`.
- Flutter implementation parity status: `PENDING`.
- Approved Flutter visual-regression baseline: none.

## 20. TRACEABILITY

| Use Case | Rule | Screen | State | Source/render | Acceptance | Task status |
|---|---|---|---|---|---|---|
| UC-FAM-001..003 | BR-IAM-001;BR-SEC-001;BR-OBS-002 | SCREEN-IH-PARENT-HOME | DEFAULT..LARGE_TEXT | Flutter view + 44 pending PNGs | Gateway/controller/widget/golden/app tests | Implemented; canonical ID and final human visual parity review pending |

### Screen-level acceptance

```gherkin
Scenario: Người lớn mở Parent Home với một Household được phép xem
  Given Adult account đã xác thực và Core API trả đúng một Household hợp lệ
  When Parent Home tải xong adult, Household, directory và ChildProfile projection
  Then màn hiển thị một primary ChildProfile action và ba nhóm quản lý
  And không đưa identifier hoặc raw child data vào URL hay telemetry

Scenario: Tài khoản có nhiều Household nhưng chưa có lựa chọn active
  Given Core API trả nhiều hơn một Household
  When chưa có active-Household contract hoặc preferred family hợp lệ
  Then màn fail closed và không tự chọn Household đầu tiên
```

### Definition of Ready

- [x] Use case, business rule, API, error, permission và route đã ánh xạ.
- [x] Đủ 15 state với applicability/lý do.
- [x] Deterministic fixture và render harness đã có.
- [ ] Product Owner cấp canonical `F-*` hoặc xác nhận màn được nhập vào F-011.

### Definition of Done

- [x] Production Flutter UI, Core API adapter, controller và routes đã triển khai.
- [x] Unit/widget/golden/app navigation tests đã chạy.
- [x] 44 Flutter candidates tồn tại.
- [x] Direction prototype có human approval thực.
- [ ] Human reviewer xác nhận Flutter candidates khớp direction trước baseline.
- [ ] Canonical Screen ID/route ownership được chốt trong catalogue.
