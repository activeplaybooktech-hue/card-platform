# Device and Adult Session Vertical Slice — Implementation Status

- Status: `IMPLEMENTED_BACKEND_F041_F042_F044_PRODUCTION_F055_CONTRACT`
- Baseline: `IDENTITY-HOUSEHOLD-1.2`
- Tasks: `TASK-IH-BE-005`, `TASK-IH-API-003`, `TASK-IH-DB-003`, `TASK-IH-EVT-003`
- UI: F-041, F-042 và F-044 đã có Flutter implementation cùng candidate
  evidence; F-044 production gateway/route dùng contract 1.2. Human visual
  approval chưa được tuyên bố.

## Implemented boundary

- Core API projections and commands: list/register/revoke devices and list/revoke adult sessions.
- Device registration creates only `UNTRUSTED` state. Trust elevation remains an approved provider seam and is not inferred from client input.
- Installation references are HMAC-digested before persistence. Optional integrity references are reduced to a boolean audit signal and are never stored or emitted.
- The current adult session is bound to the registered installation without storing access or refresh tokens.
- Device revocation atomically increments device authorization version, revokes every linked active session, writes audit and emits `DeviceTrustChanged` plus `SessionRevoked` events.
- Targeted session revocation increments its authorization version and emits one `SessionRevoked` event.
- Identical command replay returns the committed result even after the calling session has been revoked; a reused key with a changed fingerprint remains rejected.
- Device revoke requires authentication no older than five minutes; targeted session revoke requires authentication no older than fifteen minutes. Purpose-bound step-up intents remain available for both commands.
- Support and Security actors have no direct device/session permission. Self-scope checks prevent cross-account target enumeration.
- Arbitrary client reason text is converted to the allowlisted `UNSPECIFIED` value before audit/event persistence.

## Data, privacy and compatibility

- Released OpenAPI 1.1 operations, event schemas, migrations and RLS policies already contained the required contract, so this slice adds no migration and makes no contract change.
- Existing `iam.device_registration` and `iam.adult_session` tables remain forced-RLS Core-API-only resources.
- No IP address, precise location, camera frame, raw integrity token, access token or refresh token field was introduced.
- Trusted-device capacity continues to be read from the active `iam.authorization_policy`; the database trigger enforces three trusted devices per account and ten per Household.
- `SERVICE_PERMISSION_DENIED` now follows its released HTTP 403 catalogue mapping. Provider availability still needs its own future canonical error instead of overloading a permission denial.

## Verification evidence

- Authz unit tests cover adult self-service allow, Support/Security deny-by-default and five-/fifteen-minute recent-auth boundaries.
- Core API unit tests cover installation-reference redaction, purpose-bound step-up digests and reason allowlisting.
- HTTP tests cover OpenAPI-shaped projections, command headers and strict rejection of IP, precise-location, camera-frame and raw-integrity-token fields.
- PostgreSQL integration tests cover registration replay, minimal persistence, cross-account denial, stale version, terminal state, device/session replay, post-revocation session denial, schema-valid audit/outbox, policy capacity and audit/outbox rollback.
- pgTAP asserts that device/session tables contain no forbidden location, camera, raw-integrity or bearer-token columns; existing forced-RLS and client-denial checks remain active.
- Repository gates pass: lint, typecheck, full unit/contract/web/Flutter tests,
  21 integration tests, 30 pgTAP assertions, build, two Playwright smoke tests,
  Terraform format/validate and secret scan.
- Dependency audit initially found four high-severity Next.js 16.2.10 advisories. Operator/Public Web were updated to patched 16.2.11; build/e2e were rerun and the final audit reports no known vulnerabilities.

## Remaining boundaries

- No approved runtime operation promotes a device from `UNTRUSTED` to `TRUST_PENDING` or `TRUSTED`; an approved provider/task must implement that transition without accepting raw provider evidence.
- Shared Device Mode behavior remains outside this backend slice and is blocked
  by `ODG-016` plus unreleased permission/API/data/event/state contracts.
  `OD-016` governs offline-entitlement grace only; its status must be reconciled
  across programme and Ownership registers before F-055 can consume a duration.
- F-041, F-042 và F-044 mobile UI cùng deterministic Flutter candidates được
  mô tả trong các addendum dưới đây. Family-alert production contract,
  taxonomy/channel, F-055, operator UI và human visual approval vẫn là các
  boundary riêng.
- Production provider adapters, operational rate limiting, outbox delivery and support workflows remain separate tasks.

## F-041 mobile implementation addendum

- `TASK-IH-MOB-003` now implements the F-041 device-list vertical slice in
  `apps/family_mobile/lib/features/identity/device_list/`.
- The production adapter targets released OpenAPI 1.1
  `GET /v1/me/devices`, propagates correlation, strictly validates the minimal
  projection and rejects widened metadata such as IP or precise location.
- Current-device labeling is supplied only through an authenticated
  installation context; the adapter never infers it from display name,
  platform or location.
- Released OpenAPI 1.1 has no coarse-region projection. The implementation
  omits location rather than inventing it; adding that field requires a
  versioned contract/compatibility review and Owner Decision.
- Offline recovery keeps only the last in-memory snapshot and makes it
  view-only. Permission denial, invalid projection and expired sign-in hide
  protected device data.
- F-041 selection and destructive-confirmation steps are side-effect-free.
  Device detail/revocation remains the F-042 boundary and security-alert review
  remains the F-044 boundary; no success claim is emitted without a committed
  Core API result.
- A development-only `/dev/devices` route uses deterministic synthetic data.
  The canonical Account/Security production entry remains an Owner Decision.
- Adapter/controller/widget/route tests cover contract shape, bearer and
  correlation composition, errors, stale completion, telemetry redaction,
  semantics, 320–1200 px, 200% text and reduced motion.
- Fifty-six Flutter PNG candidates cover 14 applicable states and four
  viewports under `apps/family_mobile/test/goldens/pending/identity_household/`.
  Human visual approval remains `PENDING`; these are not approved baselines.

## F-042 mobile implementation addendum

- `TASK-IH-MOB-003` triển khai domain/data/controller/presentation trong
  `apps/family_mobile/lib/features/identity/device_access_detail/`.
- Released OpenAPI không có GET detail. Adapter production không sáng tạo
  contract: nó kết hợp `GET /v1/me/devices` và `GET /v1/me/sessions`, sau đó
  chọn device/session target trong projection đã được Core API cho phép.
- Device/session revoke dùng đúng released POST path, optimistic
  `expected_authorization_version`, reason allowlist, optional step-up intent,
  correlation và idempotency. Success projection được parse strict và phải
  tăng authorization version.
- Hai bước xác nhận hoàn toàn local và side-effect-free. Retry sau trạng thái
  không chắc chắn dùng lại cùng command; stale version buộc tải lại; already
  revoked được trình bày như terminal outcome trung thực.
- Không hiển thị hoặc ghi telemetry raw device/session ID, IP, vị trí chính xác,
  bearer credential hay tên thiết bị. Protected states ẩn projection.
- F-041 nối vào development route `/dev/device-access` với fixture tổng hợp.
  Production adapter đã sẵn sàng; canonical Account/Security route tiếp tục
  đóng cho tới khi authority điều hướng được duyệt.
- 52 Flutter candidate PNG bao phủ 13 state áp dụng × 4 viewport. BA PNG trong
  `design/screens/identity-household/F-042/` không bị thay thế. Human visual
  approval vẫn `PENDING`.

## F-044 mobile implementation addendum

- `TASK-IH-MOB-003` triển khai domain/controller/presentation tại
  `apps/family_mobile/lib/features/identity/security_alert/`.
- OpenAPI 1.2 và command-permission matrix có projection `NEW_DEVICE / IN_APP`,
  acknowledge command và permission. Production gateway/router đã đăng ký.
- Development route `/dev/security-alert` dùng fixture xác định và chỉ nối
  “Xem thiết bị” sang F-042 bằng opaque device reference. Không có push,
  email, SMS, provider SDK, background delivery hoặc direct PostgREST write.
- Xác nhận đánh dấu đã xem không tạo side effect. Synthetic command chỉ chuyển
  sang SUCCESS sau receipt khớp; uncertain retry dùng lại nguyên idempotency và
  correlation; stale version buộc reload.
- 52 Flutter candidate PNG bao phủ 13 state áp dụng × 4 viewport. BA PNG trong
  `design/screens/identity-household/F-044/` vẫn là design reference; human
  visual approval `PENDING`.
- Push/email/SMS taxonomy, external delivery và retention mở rộng không thuộc
  v1.2; human visual review vẫn là gate riêng.

## F-055 decision-gate addendum

- `ODG-016` is resolved by `OD-076`. `GAP-IH-BR-004`, `IH-API-027`,
  `IH-DATA-012` and `IH-EVT-025` are released in contract 1.2.
- Core API implements read/enable/enter/exit/disable with Owner-only
  configuration, per-adult account, five-minute recent auth, 300-second
  effective lock, one-time disable step-up, expected version, audit/outbox and
  offline-command denial.
- Dedicated Flutter implementation, strict production adapter/route and 56
  PNG/golden candidates are complete; human visual approval remains pending.
  Device revoke now changes the linked mode to `REVOKED` in the same
  transaction. Trusted-device elevation, durable scheduled timeout
  reconciliation and signed offline artifact issuance remain deployment
  boundaries.
