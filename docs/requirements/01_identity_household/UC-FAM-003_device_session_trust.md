# UC-FAM-003 — Độ tin cậy thiết bị và phiên người lớn

## 1. Kiểm soát tài liệu

| Trường | Giá trị |
|---|---|
| Capability | `CAP-04` |
| Feature | `FAM-003` |
| Use Case | `UC-FAM-003` |
| Module | `MOD-IAM` |
| Priority | `P0 — mandatory release gate` |
| Requirement status | `REQUIREMENT_APPROVED` |
| Implementation status | `IMPLEMENTED_BACKEND_ONLY` |
| Baseline | `IDENTITY-HOUSEHOLD-1.1` |
| Version | `1.1.0` |
| Approval source | `IDENTITY_HOUSEHOLD_BASELINE.md`; Owner Decision Register ngày `2026-07-17` |
| Business Rules | `BR-IAM-001`; `BR-IAM-003`; `BR-IAM-006` |
| Authorization contract | `IH-SEC-1.0.0`; `ADR-001` |
| Backend tasks | `TASK-IH-BE-005`; `TASK-IH-API-003`; `TASK-IH-DB-003`; `TASK-IH-EVT-003` |
| UI task | `TASK-IH-MOB-003 — NOT_STARTED` |
| Human visual approval | `PENDING` |

`OD-002`, `OD-003`, `ODG-007`, phần device/session của `ODG-013` và `ODG-015` đã được phê duyệt cho backend slice 1.1. `OD-016` về offline grace thuộc Ownership/Entitlement boundary và không được suy diễn tại đây.

## 2. Mục tiêu và ranh giới

Cho phép một người lớn:

- xem thiết bị và auth session của chính mình;
- đăng ký installation bằng metadata tối thiểu;
- revoke thiết bị hoặc session với recent-auth/version guard;
- chặn stale refresh/authorization sau revocation commit;
- không dùng IP, Wi-Fi, GPS, camera frame hoặc raw integrity token làm bằng chứng ownership.

### Trong phạm vi backend 1.1

- List/register/revoke current adult devices.
- List/revoke current adult sessions.
- Current-session revoke và targeted revoke.
- Device/session authorization version, terminal-state và replay handling.
- Audit/outbox, RLS, capacity policy và privacy-safe persistence.
- Provider-neutral seam cho trust elevation; client assertion không tự cấp trust.

### Ngoài phạm vi backend đã hoàn thành

- Runtime operation nâng `UNTRUSTED` thành `TRUST_PENDING` hoặc `TRUSTED`.
- Chọn attestation/provider cụ thể hoặc lưu raw provider evidence.
- Shared Household Device Mode và concurrent-use lease.
- Notification delivery workflow và offline grace duration.
- Mobile UI, deterministic render và human visual approval.

## 3. Tác nhân và quyền

| Tác nhân | Phạm vi |
|---|---|
| `ADULT_AUTHENTICATED` | List/register/revoke thiết bị hoặc session thuộc chính account. |
| `CORE_API_IDENTITY` | Xác minh current session, policy/version, transaction, audit và outbox. |
| `R-SUPPORT` | Không direct device/session permission trong baseline này. |
| `R-SECURITY` | Không direct self-service operation; chỉ workflow riêng được duyệt. |
| `R-OWNER`, `R-COADMIN`, `R-CAREGIVER` | Household role không mở quyền đọc session của adult khác. |
| Trẻ / ChildProfile | Không sở hữu device binding, auth session hoặc credential. |
| `R-AGENT` | Không trust/revoke/unlock device hoặc session. |

Authorization dựa trên adult account self-scope và committed authorization version, không dựa trên UI visibility hay device-supplied role.

## 4. Trigger, điều kiện trước và kết quả

### Trigger

- Adult đăng nhập trên installation chưa đăng ký.
- Adult mở danh sách thiết bị hoặc phiên đăng nhập.
- Adult revoke thiết bị, current session hoặc session khác.
- Protected request dùng authorization version đã stale sau revocation.

### Điều kiện trước

- Adult session hợp lệ và thuộc caller.
- Installation reference có định dạng hợp lệ, được HMAC digest trước persistence.
- Target device/session thuộc chính account.
- Revoke device có recent-auth tối đa năm phút; targeted session revoke tối đa mười lăm phút.
- Expected authorization/resource version còn hiệu lực.
- POST command có idempotency/correlation headers.

### Kết quả thành công

- Device registration tạo duy nhất trạng thái `UNTRUSTED`.
- Device revoke tăng authorization version và revoke linked active sessions atomically.
- Session revoke tăng session authorization version và phát một terminal event.
- Identical replay trả committed outcome mà không phát audit/event lần hai.
- Protected request tiếp theo bằng stale/revoked session bị từ chối.

### Kết quả thất bại

- Không lộ target thuộc account khác.
- Không partial revoke/audit/outbox.
- Không lưu access token, refresh token, camera frame, location hoặc raw integrity evidence.

## 5. Luồng chính

1. Adult yêu cầu list device/session projection của chính account.
2. Core API lọc metadata tối thiểu và đánh dấu current context an toàn.
3. Khi đăng ký, client gửi installation reference và metadata allowlist.
4. Core API HMAC-digest reference, kiểm tra capacity/policy và tạo `UNTRUSTED`.
5. Adult chọn revoke target và hoàn tất recent-auth purpose nếu cần.
6. Core API khóa target, kiểm tra expected authorization version và terminal state.
7. Device/session mutation, linked revocation, audit, outbox và idempotency outcome commit cùng transaction.
8. Mọi refresh/protected request sau commit kiểm tra authorization version mới.

## 6. Luồng thay thế và ngoại lệ

- Identical registration/revoke replay trả original result.
- Same key với changed fingerprint trả `IDEMPOTENCY_KEY_REUSED`.
- Target account khác trả generic denial, không xác nhận target tồn tại.
- Stale expected version trả `STALE_RESOURCE_VERSION`.
- Revoke target đã terminal nhưng không phải identical replay trả `DEVICE_ALREADY_REVOKED` hoặc `SESSION_ALREADY_REVOKED`.
- Current session revoke hoàn tất response rồi mọi request tiếp theo nhận `SESSION_REVOKED`.
- Capacity vượt policy trả `DEVICE_LIMIT_REACHED`; không tự xóa thiết bị cũ.
- Audit/outbox failure rollback toàn bộ mutation.
- Provider/trust elevation không có approved runtime operation phải fail closed, không dùng `SERVICE_PERMISSION_DENIED` để giả lập thành công.

## 7. Business Rules và privacy

| Rule | Áp dụng |
|---|---|
| `BR-IAM-001` | Device/session luôn thuộc adult auth principal, không thuộc trẻ. |
| `BR-IAM-003` | Revoke nhạy cảm yêu cầu recent-auth theo purpose/TTL đã duyệt. |
| `BR-IAM-006` | Revocation có hiệu lực ngay với authorization mới sau commit. |

Không được lưu hoặc sử dụng như hard lock:

- IP address, Wi-Fi identifier, GPS hoặc precise location;
- camera frame, biometric hoặc raw device fingerprint;
- raw integrity/attestation token;
- bearer/access/refresh token;
- child data hoặc unrestricted client reason.

Client reason ngoài allowlist được chuyển thành `UNSPECIFIED` trước audit/event persistence.

## 8. Dữ liệu, transaction, idempotency và concurrency

- `iam.device_registration` và `iam.adult_session` là forced-RLS, Core-API-only resources.
- Installation reference được HMAC digest trước persistence.
- Integrity input chỉ tạo allowlisted boolean/risk signal; raw input không lưu hoặc emit.
- Capacity đọc từ active `iam.authorization_policy`: ba trusted devices/account, mười/Household.
- Device revoke + linked sessions + authorization version + audit/outbox là một transaction.
- Targeted session revoke + version + audit/outbox là một transaction.
- Revoke/refresh race dùng committed authorization version; stale request không được phát authorization mới.

Offline device chỉ nhận revocation khi đồng bộ hoặc authorization cục bộ hết hiệu lực. Baseline không tuyên bố có thể xóa vật lý tức thời.

## 9. Contract mapping

### OpenAPI 1.1

- `listCurrentAdultDevices`
- `registerCurrentAdultDevice`
- `revokeCurrentAdultDevice`
- `listCurrentAdultSessions`
- `revokeCurrentSession`
- `revokeCurrentAdultSession`
- `revokeAllCurrentAdultSessions`

### Event schemas

- `DeviceTrustChanged.v1`
- `SessionRevoked.v1`

### Errors

`AUTH_RECENT_LOGIN_REQUIRED`, `DEVICE_ALREADY_REVOKED`, `SESSION_ALREADY_REVOKED`, `SESSION_REVOKED`, `DEVICE_LIMIT_REACHED`, `SERVICE_PERMISSION_DENIED`, `IDEMPOTENCY_KEY_REUSED`, `STALE_RESOURCE_VERSION`, `AUDIT_WRITE_FAILED`.

## 10. Audit, telemetry và NFR

- Audit chứa opaque device/session IDs, action, terminal outcome, allowlisted reason, authorization version và correlation.
- Không audit raw installation reference, provider evidence, token, IP/location hoặc child data.
- Support/Security direct operation bị deny-by-default.
- Registration/revocation retry-safe và observable.
- Device/session capacity là versioned server policy, không hard-code trong client.
- Unknown policy/version/provider seam fail closed.

## 11. UI/state requirement

Các Screen Requirement canonical: `F-041`, `F-042`, `F-044`, `F-055` trong `screens/`.

- Plane/layer: `PARENT / TRUST`.
- F-041/F-042/F-044 evidence hiện hữu tiếp tục `PENDING_HUMAN_REVIEW`.
- F-055 đã chốt hành vi theo `OD-076` / `ODG-016` và phát hành contract 1.2.
  Dedicated Flutter UI, trusted-device elevation provider, durable timeout
  reconciler, device-revoke linkage và signed offline-artifact issuer vẫn là
  deployment boundary. Không tạo renderer/screenshot giả.
- Không thay đổi UI, prototype, manifest hoặc visual baseline trong backend documentation close-out.
- Human visual approval tiếp tục `PENDING`.

### Emotional and trust boundary

Người lớn phải phân biệt được thiết bị, phiên đăng nhập và trạng thái đã thu hồi; phải hiểu revocation online đã có hiệu lực nhưng thiết bị ngoại tuyến không bị xóa vật lý ngay. UI không được dùng security badge giả hoặc hiển thị precise location.

## 12. Acceptance và traceability

- Canonical feature: `tests/acceptance/01_identity_household/UC-FAM-003_device_session_trust.feature`.
- Backend evidence: `services/core_api/src/identity/`, `services/core_api/test/identity.http.test.ts`.
- Data/RLS evidence: `supabase/migrations/`, `supabase/tests/`.
- Runtime/race evidence: `tests/integration/identity-runtime.test.ts`.
- Package trace: `tasks/identity_household/TRACEABILITY_UPDATE.md`.

Scenario bắt buộc bao gồm minimal registration/replay, forbidden-field rejection, cross-account denial, stale/terminal conflict, device/session revoke replay, current-session denial after revoke, capacity policy, audit/outbox rollback và reconnect bằng protected request sau committed revocation.

## 13. Definition of Ready và Definition of Done

### Requirement/backend readiness

- [x] UC-FAM-003 là P0 và baseline 1.1 đã duyệt.
- [x] OpenAPI/error/event/state/data contracts được version hóa.
- [x] Self-scope, privacy allowlist và race behavior có negative acceptance.

### Backend completion

- [x] `TASK-IH-BE-005` và dependency API/DB/EVT được triển khai.
- [x] Unit, contract, integration, RLS, capacity và privacy tests có evidence.
- [x] Không có raw provider evidence, location, camera frame hoặc bearer token trong persistence/log.

### Downstream completion

- [ ] Trust-elevation provider operation chỉ triển khai qua approved follow-on task.
- [ ] Offline grace, shared-device, concurrent-use và notification delivery chỉ theo module/decision riêng.
- [ ] Mobile UI, deterministic render, accessibility review và human visual approval hoàn tất.
