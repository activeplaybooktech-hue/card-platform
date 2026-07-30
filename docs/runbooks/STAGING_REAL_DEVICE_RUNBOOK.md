# Staging và kiểm thử trên thiết bị thật

Ngày kiểm tra: `2026-07-29`

Runbook này phân biệt rõ việc bắt buộc Chủ sở hữu thực hiện với việc Codex có
thể triển khai. Không gửi mật khẩu, API key, database URL, OTP, keystore hoặc
file `key.properties` qua chat.

## Trạng thái đã được triển khai trong repository

- Android có flavor riêng `staging` với application ID
  `com.activeplaybook.family.staging`.
- Staging không còn dùng fixture/provider giả. Chỉ `dev` được phép dùng dữ
  liệu tổng hợp.
- Lệnh chạy/build staging bắt buộc đọc file cấu hình riêng, kiểm tra HTTPS,
  metadata build và chặn placeholder/secret.
- Core API chấp nhận `APP_ENV=staging`; cấu hình staging chặn database local và
  mọi shortcut xác thực tổng hợp.
- Android release signing đọc file bị Git bỏ qua và không được phép fallback
  sang debug key.
- VS Code có launch `Family Mobile: Staging Android (chọn thiết bị)`.
- Chrome local có launch `Family Mobile: Staging Web Real Data (Chrome)`;
  browser dùng transport HTTP thật và Core API chỉ cho phép CORS origin nằm
  trong allowlist.
- CI chỉ compile bằng file mẫu không triển khai được. File mẫu không thể dùng
  để chạy staging thật.

## Phân công

| Việc | Ai thực hiện | Lý do |
|---|---|---|
| Chọn nhà cung cấp/region/plan cho Core API | **BẠN** | Có điều khoản, chi phí và quyền sở hữu tài khoản |
| Tạo Supabase project staging | **BẠN** | Có tài khoản, quota và dữ liệu bí mật |
| Chọn SMTP, xác minh domain gửi mail | **BẠN** | Có hợp đồng dịch vụ và thay đổi DNS |
| Sở hữu/cấu hình domain staging | **BẠN** | Chỉ Chủ sở hữu có quyền DNS |
| Tạo, nhập mật khẩu và sao lưu Android upload key | **BẠN** | Khóa ký phải do Chủ sở hữu giữ |
| Chấp nhận Play Console/Apple Developer agreements | **BẠN** | Là hành động pháp lý/tài chính |
| Viết cấu hình, preflight, build scripts, adapter staging | **CODEX** | Đã triển khai trong repo |
| Chạy migration, deploy, smoke API sau khi tài khoản sẵn sàng | **CODEX** | Thực hiện sau khi bạn xác nhận đúng target |
| Build APK/AAB, cài lên máy và chạy test kỹ thuật | **CODEX** | Thực hiện sau khi endpoint/key hợp lệ |
| Nhập OTP và đánh giá nội dung/visual thực tế | **BẠN** | OTP và human review không được tự phê duyệt |

## Giai đoạn 1 — những việc bạn bắt buộc phải làm

### 1. Chọn target Core API

Gửi lại bốn thông tin không bí mật sau:

```text
Core API provider:
Region:
Plan/cost classification đã chấp nhận:
API hostname dự kiến, ví dụ api-staging.<domain-của-bạn>:
```

Không tự chạy `terraform apply`: thư mục Terraform hiện chưa có provider,
backend hay tài nguyên. Khi có bốn thông tin trên, Codex sẽ bổ sung deployment
adapter/Docker/CI đúng target, cập nhật ADR và cost register rồi triển khai.

### 2. Tạo Supabase project staging riêng

Trong Supabase Dashboard:

1. Chọn **New project**.
2. Đặt tên có chữ `staging`; không dùng project production.
3. Chọn region gần Core API.
4. Chọn plan sau khi kiểm tra quota/chi phí hiện hành. Không bắt đầu trial,
   nhập thẻ hoặc bật auto-upgrade ngoài phê duyệt chi phí của bạn.
5. Tạo database password mạnh và lưu trong password manager.
6. Ghi lại ở nơi riêng: project reference, project URL, database connection
   string và publishable key.
7. Không gửi các giá trị đó qua chat. Chỉ xác nhận: `Supabase staging đã tạo`.

Tiếp theo, mở terminal tại root repository và đăng nhập CLI:

```powershell
corepack pnpm exec supabase login
corepack pnpm exec supabase link --project-ref <PROJECT_REF>
```

Đây là hai bước có browser/account nên bạn thực hiện. Khi lệnh `link` hoàn tất,
hãy báo `Supabase staging đã link`; Codex sẽ chạy `db push --dry-run`, review
diff, áp migration và kiểm tra danh sách migration.

### 3. Cấu hình email staging

Email OTP gửi đến người ngoài nhóm Supabase cần SMTP riêng:

1. Chọn nhà cung cấp SMTP và xác nhận license, giới hạn miễn phí, giá theo
   request/tháng, storage/log retention và egress.
2. Tạo sender dành riêng cho staging, ví dụ
   `no-reply-staging@<domain-của-bạn>`.
3. Thêm DNS records mà nhà cung cấp yêu cầu (SPF/DKIM và record xác minh).
4. Trong Supabase Auth SMTP settings, nhập host, port, username, password và
   sender. Không gửi các giá trị này cho Codex.
5. Gửi thử đến đúng một tài khoản tester người lớn; không dùng email của trẻ.
6. Báo lại `SMTP staging gửi/nhận thành công`.

Nếu chưa hoàn thành bước này, chỉ thành viên project có thể nhận mail theo
giới hạn mặc định của Supabase; không được ghi nhận email OTP là đã test
production-like.

### 4. Tạo file cấu hình bí mật cục bộ

Sao chép hai file mẫu:

```powershell
Copy-Item config/staging/mobile.dart-defines.example.json config/staging/mobile.dart-defines.json
Copy-Item config/staging/core-api.example.env config/staging/core-api.env
```

Mở `config/staging/mobile.dart-defines.json` và thay:

- `AP_API_BASE_URL`: HTTPS public URL của Core API staging, không có query,
  credential hoặc dấu `/` thừa không cần thiết;
- `AP_APP_VERSION`: version đang test, ví dụ `0.1.0-staging`;
- `AP_BUILD_NUMBER`: số nguyên tăng dần;
- `AP_COMMIT`: Git commit SHA 7–40 ký tự.

Mở `config/staging/core-api.env` và thay mọi placeholder. Tạo digest secret
bằng công cụ mật mã cục bộ, ví dụ:

```powershell
openssl rand -hex 32
```

Nhập kết quả trực tiếp vào file hoặc secret store, không để nó xuất hiện trong
shell history nếu máy dùng chung. Hai file thật đã bị `.gitignore` loại trừ.
Sau khi lưu, bạn chỉ cần báo `Đã điền hai file staging`; Codex sẽ chạy:

```powershell
corepack pnpm mobile:staging:preflight
corepack pnpm server:staging:preflight
```

Preflight chỉ in tên trường lỗi, không in giá trị bí mật.

### 5. Tạo Android upload key

Thao tác này cần bạn tự chọn và nhập mật khẩu:

```powershell
New-Item -ItemType Directory -Force apps/family_mobile/android/keystores
keytool -genkeypair -v `
  -keystore apps/family_mobile/android/keystores/active-playbook-staging-upload.jks `
  -keyalg RSA -keysize 2048 -validity 10000 `
  -alias active-playbook-staging
Copy-Item apps/family_mobile/android/key.properties.example apps/family_mobile/android/key.properties
```

Sửa `apps/family_mobile/android/key.properties` đúng đường dẫn/key alias và
mật khẩu vừa tạo. Sau đó:

1. Sao lưu `.jks`, alias và mật khẩu vào kho bí mật do bạn kiểm soát.
2. Không commit, gửi chat hoặc dùng chung khóa production.
3. Báo `Android staging key đã sẵn sàng`; Codex sẽ preflight và build AAB.

### 6. Tạo ứng dụng Internal testing trên Google Play

Trong Play Console:

1. Tạo app staging với package
   `com.activeplaybook.family.staging`.
2. Bật Play App Signing theo hướng dẫn của Google.
3. Tạo track **Internal testing** và danh sách tester người lớn.
4. Hoàn thành các biểu mẫu bắt buộc bằng thông tin pháp lý/thực tế của bạn;
   Codex không tự tạo khai báo privacy/data-safety.
5. Sau khi Codex build AAB, bạn tải AAB lên, tạo release và chia sẻ opt-in
   link với tester.

Đăng ký Play Console, tài khoản nhà phát triển và các yêu cầu pháp lý/chi phí
là việc Chủ sở hữu; không được suy diễn là đã phê duyệt chỉ vì local build
thành công.

## Giai đoạn 2 — Codex thực hiện sau tín hiệu của bạn

Khi các tín hiệu ở trên đã đủ, Codex sẽ:

1. Chạy toàn bộ test local, contract, integration và RLS trước khi chạm staging.
2. Chạy migration dry-run, review SQL, áp migration lên đúng project staging
   và xác minh migration history.
3. Triển khai Core API lên target đã duyệt với secret store của target; không
   đưa provider key/database URL vào image hoặc source.
4. Kiểm tra `GET /health`, `GET /ready`, TLS, CORS/host routing, correlation ID,
   log redaction và lỗi unauthorized.
5. Chạy preflight mobile và cài debug staging trực tiếp lên thiết bị:

   ```powershell
   flutter devices
   corepack pnpm mobile:run:staging
   ```

6. Build bản phân phối nội bộ:

   ```powershell
   corepack pnpm mobile:build:staging:release
   ```

7. Bàn giao đường dẫn AAB và checklist test; không upload/publish ngoài track
   bạn đã chọn nếu chưa có xác nhận target chính xác.

## Chạy local nhưng dùng dữ liệu staging thật

Đây là đường chạy mặc định để test nhanh, không cần upload Play Store:

```text
Chrome/Android chạy từ VS Code
  → Core API staging qua HTTPS
  → Supabase staging
```

Sau khi `config/staging/mobile.dart-defines.json` có endpoint thật và Core API
đã deploy, chạy trên Chrome:

```powershell
corepack pnpm mobile:staging:preflight
corepack pnpm mobile:run:web:staging
```

Hoặc chọn `Family Mobile: Staging Web Real Data (Chrome)` trong Run and Debug.
Origin được cố định tại `http://127.0.0.1:7358`; Core API staging phải có:

```text
AP_WEB_ALLOWED_ORIGINS=http://127.0.0.1:7358
```

Chạy app local trên điện thoại Android qua USB:

```powershell
flutter devices
corepack pnpm mobile:run:staging
```

Hai lệnh đều dùng cùng adapter/API/dữ liệu staging thật. Chrome dùng để test
nhanh nghiệp vụ, responsive, lỗi API và session. Android thật vẫn bắt buộc cho
Passkey, notification permission, attestation, lifecycle/background và hành vi
mạng của thiết bị.

Không đổi `AP_API_BASE_URL` thành Supabase URL và không đưa database/provider
key vào file mobile. Client luôn đi qua Core API.

## Chạy hoàn toàn local với Core API/PostgreSQL thật

Chế độ này dùng để phát triển ngay trước khi có tài khoản staging:

```text
Chrome local
  → Core API local
  → PostgreSQL + RLS + audit + outbox trong Supabase Docker local
```

Nó không dùng gateway/fixture của Flutter. Các command Household ghi vào
database local thật và vẫn đi qua Core API, authorization, idempotency,
correlation, audit và RLS. Identity local vẫn dùng `LOCAL_SYNTHETIC`, vì vậy
email OTP/SMTP/passkey chưa phải provider staging thật.

Trước lần đăng nhập đầu tiên, kiểm tra riêng trong `.env.local`:

- `AP_LOCAL_IDENTITY_SUBJECT` là email tester tổng hợp sẽ nhập trên app;
- `AP_LOCAL_IDENTITY_PROOF` phải là chuỗi chỉ gồm chữ số (nên dùng 16 chữ số
  cho local) vì màn OTP không nhận ký tự khác;
- không gửi hai giá trị này qua chat.

Nếu sửa một trong hai giá trị, dừng và chạy lại Core API trước khi đăng nhập.

Chạy:

```powershell
corepack pnpm dev:supabase
corepack pnpm dev:local-real
```

Hoặc khởi động Core API bằng `corepack pnpm dev:api`, rồi chọn
`Family Mobile: Local API Real Data (Chrome)` trong VS Code.

Entry point `main_local_real.dart` dùng composition staging không fixture.
HTTP chỉ được phép tới `localhost`, `127.0.0.1` hoặc `::1` trong entry point
này. Staging remote và production vẫn bắt buộc HTTPS.

Để nâng từ database local thật lên toàn bộ provider staging thật, hoàn thành
Supabase staging, SMTP và Core API HTTPS ở Giai đoạn 1 rồi chuyển sang
`mobile:run:web:staging`; không đổi logic UI.

## Giai đoạn 3 — bạn test luồng thật

Chuẩn bị hai tài khoản tester người lớn, một Household tổng hợp và hồ sơ trẻ
chỉ dùng biệt danh giả. Không dùng dữ liệu thật của trẻ.

### Identity và recovery

1. Mở app từ Internal testing hoặc bản USB staging.
2. Yêu cầu email OTP; kiểm tra app không tiết lộ email có tồn tại hay không.
3. Nhập OTP đúng, OTP sai, OTP hết hạn và yêu cầu gửi lại.
4. Đăng xuất/đăng nhập lại và chạy recovery email.
5. Xác nhận không có Supabase token/provider term xuất hiện trên UI.

### Household

1. Tạo Household, thoát app và mở lại để xác nhận dữ liệu đến từ server.
2. Tạo lời mời F-038; dùng tester thứ hai chấp nhận/từ chối.
3. Kiểm tra F-037 hiển thị thành viên và lời mời chờ đúng projection.
4. Tạo ChildProfile tối thiểu F-010 bằng biệt danh giả.
5. Chọn quyền Caregiver F-040; dùng tài khoản Caregiver kiểm tra không xem
   được hồ sơ ngoài phạm vi.
6. Sửa/lưu trữ F-054; kiểm tra retry, offline, session expired và read-only.

### Thiết bị và bảo mật

1. Đăng nhập cùng tài khoản trên hai thiết bị.
2. Kiểm tra F-041/F-042 có thiết bị hiện tại, thiết bị khác và thu hồi phiên.
3. Kiểm tra thiết bị bị thu hồi không tiếp tục dùng bearer token cũ.
4. Kiểm tra F-044 chỉ có cảnh báo `NEW_DEVICE` trong app theo contract 1.2.
5. Kiểm tra F-051 đồng bộ text size, reduced motion, caption, language và data
   saver giữa hai lần đăng nhập.
6. Kiểm tra F-055 Owner enable/enter/exit/disable; Caregiver không được cấu
   hình; mọi command offline phải bị từ chối.

Ghi lại timestamp, app version/build, commit SHA, model/OS thiết bị, account
tester alias, expected/actual result và correlation ID. Che email, token, OTP,
Household ID, child profile ID và provider key khỏi ảnh/log.

## Các capability chưa được phép đánh dấu “đã test production thật”

### Passkey

Bạn phải cung cấp domain RP, Android signing certificate fingerprint, Apple
Team ID/bundle ID và phê duyệt platform adapter/dependency. Android cần
`https://<rp-domain>/.well-known/assetlinks.json` trả HTTP 200; iOS cần
Associated Domains `webcredentials:<rp-domain>`. Chỉ sau đó Codex mới triển
khai native adapter, backend challenge verification và negative tests.

### Device attestation

Bạn phải tạo/chọn Google Cloud project, liên kết Play Console và chấp nhận
quota/chi phí của Play Integrity. Codex sau đó mới cấu hình nonce/request hash,
server verification, replay protection và degraded-state policy.

### Notification OS và gửi ra ngoài

F-044 v1 chỉ có `IN_APP`; chưa chọn push/email/SMS provider. F-051 lưu tùy chọn
tài khoản nhưng platform permission adapter/delivery provider chưa được duyệt.
Bạn cần quyết định channel/provider và chi phí trước khi Codex triển khai.

### Signed offline authorization và external outbox

F-055 hiện fail closed khi offline; chưa có signer/attestation contract. Outbox
được commit cùng transaction nhưng chưa có external delivery target. Bạn phải
chọn trust boundary, key custody, scheduler/delivery target và retention/cost.

## Tài liệu chính thức dùng cho runbook

- Flutter flavors:
  <https://docs.flutter.dev/deployment/flavors>
- Flutter Android device setup:
  <https://docs.flutter.dev/platform-integration/android/setup>
- Flutter Android signing/release:
  <https://docs.flutter.dev/deployment/android>
- Supabase environment management:
  <https://supabase.com/docs/guides/deployment/managing-environments>
- Supabase migrations:
  <https://supabase.com/docs/guides/deployment/database-migrations>
- Supabase custom SMTP:
  <https://supabase.com/docs/guides/auth/auth-smtp>
- Android Credential Manager prerequisites:
  <https://developer.android.com/identity/credential-manager/prerequisites>
- Apple Passkey associated domains:
  <https://developer.apple.com/documentation/authenticationservices/connecting-to-a-service-with-passkeys>
- Play Integrity setup:
  <https://developer.android.com/google/play/integrity/setup>
