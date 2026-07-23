# UC-FAM-001 — Vòng đời tài khoản người lớn

## 1. Kiểm soát tài liệu

| Trường | Giá trị |
|---|---|
| Capability | `CAP-02` |
| Feature | `FAM-001` |
| Use Case | `UC-FAM-001` |
| Module | `MOD-IAM` |
| Priority | `P0` |
| Requirement status | `REQUIREMENT_APPROVED` |
| Implementation status | `IMPLEMENTED_BACKEND_ONLY` |
| Baseline | `IDENTITY-HOUSEHOLD-1.1` |
| Version | `1.1.0` |
| Approval source | `IDENTITY_HOUSEHOLD_BASELINE.md`; Owner Decision Register ngày `2026-07-17` |
| Business Rules | `BR-IAM-001..003` |
| Authorization contract | `IH-SEC-1.0.0`; `ADR-001` |
| Backend tasks | `TASK-IH-BE-001`; `TASK-IH-API-001`; `TASK-IH-DB-001`; `TASK-IH-RLS-001`; `TASK-IH-EVT-001` |
| UI task | `TASK-IH-MOB-001 — NOT_STARTED` |
| Human visual approval | `PENDING` |

`OD-001..003`, `OD-065..067`, `ODG-010` và phần Identity của `ODG-013` đã được phê duyệt cho baseline 1.1. `OD-041..043` vẫn điều khiển privacy/deletion ngoài backend slice này và không được suy diễn thành hành vi production.

## 2. Mục tiêu và ranh giới

Cho phép một người lớn dùng tài khoản riêng để đăng ký, xác thực, thực hiện recent-auth, quản lý factor, khôi phục quyền truy cập và kết thúc phiên mà:

- không tạo credential hoặc security principal cho trẻ;
- không tiết lộ account có tồn tại hay không;
- không cho client gọi trực tiếp provider hoặc business data store;
- không tự thay đổi Household ownership hoặc entitlement;
- không ghi OTP, proof, bearer/refresh token hay recovery secret vào log.

### Trong phạm vi backend 1.1

- `GET /v1/me`, permission projection và danh sách Household của người lớn.
- Passkey là phương thức chính; email OTP là fallback, qua adapter/registry provider-neutral.
- Challenge request/verify, purpose-bound step-up, thêm factor và hoàn tất recovery.
- Logout phiên hiện tại và revoke-all các phiên của chính account.
- Idempotency, correlation, version guard, rate/error boundary, immutable audit và transactional outbox.

### Ngoài phạm vi backend đã hoàn thành

- Chọn hoặc triển khai production auth provider cụ thể.
- Account deletion/DSR fulfillment, legal hold và entitlement disposition.
- Support takeover, ownership transfer hoặc break-glass ngoài workflow được duyệt.
- Mobile UI, deterministic render và human visual approval.

## 3. Tác nhân và quyền

| Tác nhân | Phạm vi |
|---|---|
| `ADULT_PUBLIC` | Yêu cầu và xác minh challenge bằng phản hồi không enumeration. |
| `ADULT_AUTHENTICATED` | Đọc projection và thao tác trên chính identity/session của mình. |
| `CORE_API_IDENTITY` | Xác minh provider response, thực thi policy, transaction, audit và outbox. |
| `R-SUPPORT` | Chỉ workflow support/recovery được phê duyệt riêng; không reset credential hoặc chuyển ownership trực tiếp. |
| `R-SECURITY` | Chỉ security workflow được phê duyệt; không có self-service account permission. |
| Trẻ / ChildProfile | `DENY`; không account, challenge, factor, session hoặc recovery. |
| `R-AGENT` | `DENY` mọi approve, unlock, impersonation, recovery completion hoặc account deletion. |

Core API là authorization boundary. Supabase RLS được bật và forced như defense-in-depth; client không có direct business PostgREST access.

## 4. Trigger, điều kiện trước và kết quả

### Trigger

- Người lớn bắt đầu đăng ký hoặc đăng nhập.
- Người lớn cần xác thực lại trước hành động nhạy cảm.
- Người lớn thêm phương thức xác thực hoặc lấy lại quyền truy cập.
- Người lớn logout phiên hiện tại hoặc revoke-all.

### Điều kiện trước

- Challenge có purpose, subject binding, TTL, attempt limit và digest hợp lệ.
- Command nhạy cảm có `Idempotency-Key`, `X-Correlation-ID` và recent-auth đúng purpose.
- Actor/session/resource version còn hiệu lực.
- Provider adapter được cấu hình; production thiếu adapter phải fail closed.

### Kết quả thành công

- Chỉ một adult identity/session effect được commit.
- Challenge một lần chuyển terminal và không thể replay tạo side effect mới.
- Recovery/factor/session rotation, audit, outbox và idempotency outcome cùng transaction.
- Response trả correlation ID và projection tối thiểu theo OpenAPI 1.1.

### Kết quả thất bại

- Không tạo account/session/factor trùng.
- Không có credential rotation hoặc revocation một phần.
- Không lộ account, provider subject, secret hoặc dữ liệu của actor khác.

## 5. Luồng chính

1. Adult yêu cầu challenge với method/purpose được policy cho phép.
2. Core API trả uniform acknowledgement, không xác nhận account tồn tại.
3. Adult gửi proof cho đúng challenge.
4. Core API xác minh purpose, subject, TTL, attempt, digest và replay state.
5. Khi hợp lệ, Core API tạo hoặc tiếp tục adult identity/session trong transaction.
6. Audit/outbox/idempotency outcome được ghi cùng domain mutation.
7. Adult có thể tạo step-up intent cho hành động nhạy cảm.
8. Factor/recovery/session command chỉ chạy khi actor, purpose và recent-auth guard đạt.

## 6. Luồng thay thế và ngoại lệ

- Passkey không khả dụng: dùng email OTP theo `OD-001`; không tự bật password, phone OTP hoặc social login.
- Challenge hết hạn: trả `AUTH_OTP_EXPIRED`; tạo challenge mới theo rate policy.
- Challenge đã dùng: trả `AUTH_OTP_REPLAYED`; không phát session mới.
- Provider hoặc account conflict: trả lỗi generic phù hợp và fail closed.
- Recovery thua version guard: trả `AUTH_RECOVERY_CONFLICT`; không partial rotation.
- Current logout đã commit: response hoàn tất rồi refresh tiếp theo bị từ chối.
- Revoke-all replay cùng fingerprint: trả original outcome; khác fingerprint trả `IDEMPOTENCY_KEY_REUSED`.
- Audit/outbox không ghi được: rollback mutation và trả `AUDIT_WRITE_FAILED`.

## 7. Business Rules và validation

| Rule | Áp dụng |
|---|---|
| `BR-IAM-001` | Chỉ người lớn tạo và sở hữu auth account. |
| `BR-IAM-002` | Mọi child credential/account request bị từ chối. |
| `BR-IAM-003` | Recent-auth áp dụng server-side theo action/purpose và TTL đã duyệt. |

Validation bắt buộc:

- schema `additionalProperties: false` tại HTTP boundary;
- challenge/factor/method nằm trong allowlist;
- UUID/correlation/idempotency header đúng contract;
- không nhận provider/model ID làm domain invariant;
- không nhận hoặc log raw OTP, passkey proof, recovery proof, access/refresh token.

## 8. Dữ liệu, transaction, idempotency và concurrency

- Platform chỉ lưu projection/reference tối thiểu; provider secret nằm ngoài domain store.
- Subject/provider/idempotency references dùng HMAC digest.
- Idempotency scope gồm actor, command và target; canonical fingerprint không chứa secret.
- Identical replay trả original status/body; changed payload trả `IDEMPOTENCY_KEY_REUSED`.
- Challenge consume dùng một terminal winner.
- Recovery completion kiểm tra expected account version.
- Session/factor/recovery mutation, authorization version, audit và outbox cùng transaction.

Retention và account-deletion disposition vẫn theo `OD-041..043`; baseline này không tự chọn thời hạn.

## 9. Contract mapping

### OpenAPI 1.1

- `getCurrentAdult`
- `getCurrentPermissions`
- `listCurrentAdultFamilies`
- `requestAdultAuthChallenge`
- `verifyAdultAuthChallenge`
- `createStepUpIntent`
- `completeAccountRecovery`
- `addAuthenticationFactor`
- `revokeCurrentSession`
- `revokeAllCurrentAdultSessions`

### Event schemas

- `IdentityAccountChanged.v1`
- `AuthenticationFactorChanged.v1`
- `RecoveryChanged.v1`
- `SessionRevoked.v1`

### Errors

`AUTH_INVALID_CREDENTIALS`, `AUTH_ACCOUNT_CONFLICT`, `AUTH_OTP_EXPIRED`, `AUTH_OTP_REPLAYED`, `AUTH_RECOVERY_CONFLICT`, `AUTH_RECENT_LOGIN_REQUIRED`, `AUTH_ACCOUNT_SUSPENDED`, `RATE_LIMITED`, `IDEMPOTENCY_KEY_REUSED`, `STALE_RESOURCE_VERSION`, `AUDIT_WRITE_FAILED`.

## 10. Audit, telemetry và NFR

- Audit append-only chứa actor/subject/resource opaque IDs, command, outcome, reason, authorization decision, idempotency reference và correlation ID.
- Không audit OTP, proof, token, provider secret, raw child data hoặc unrestricted free text.
- Telemetry chỉ dùng route/handler/outcome/error/correlation allowlist.
- Unknown permission/method/provider configuration fail closed.
- Revocation có hiệu lực theo committed authorization version.
- Retry không được tạo duplicate identity, factor, recovery completion hoặc session.

## 11. UI/state requirement

Các Screen Requirement canonical: `F-001`, `F-003`, `F-004`, `F-005`, `F-006`, `F-043`, `F-051`, `F-053` trong `screens/`.

- Plane/layer: `PARENT / TRUST`.
- Mọi screen giữ đủ 15-state assessment theo Screen Design Deliverable Contract.
- Prototype/render hiện hữu chỉ là BA evidence; trạng thái nào chưa có renderer tiếp tục `NOT_STARTED` hoặc blocker thật.
- Không đổi hoặc tự tạo screenshot/baseline trong backend documentation close-out này.
- Human visual approval tiếp tục `PENDING`; AI/Codex không được tự phê duyệt.

### Emotional and trust boundary

Người lớn phải hiểu thao tác nào đã hoàn tất, phiên nào còn hiệu lực và cách tiếp tục khi challenge/recent-auth hết hạn. UI không được enumeration, tạo urgency giả, dùng thuật ngữ vận hành hoặc hứa recovery/retention chưa được phê duyệt.

## 12. Acceptance và traceability

- Canonical feature: `tests/acceptance/01_identity_household/UC-FAM-001_adult_account_lifecycle.feature`.
- Backend evidence: `services/core_api/src/identity/`, `services/core_api/test/`, `tests/integration/identity-runtime.test.ts`.
- Data/RLS evidence: `supabase/migrations/`, `supabase/tests/`.
- Package trace: `tasks/identity_household/TRACEABILITY_UPDATE.md`.

Các scenario bắt buộc bao gồm identical replay, changed-payload conflict, passkey/OTP seam, expired/replayed OTP, current logout, expired recent-auth, purpose-bound step-up, recovery rotation, audit failure, missing correlation và child-has-no-auth-row.

## 13. Definition of Ready và Definition of Done

### Requirement/backend readiness

- [x] Baseline 1.1, Owner Decisions, permission matrix và ADR được duyệt.
- [x] OpenAPI/error/event/state/data contracts được version hóa.
- [x] Backend task có rollback, negative test và privacy boundary.

### Backend completion

- [x] `TASK-IH-BE-001` và dependency API/DB/RLS/EVT được triển khai.
- [x] Unit, contract, integration, RLS và security checks có evidence.
- [x] Không có child auth principal hoặc secret trong audit/log.

### Downstream completion

- [ ] Production provider adapter/deployment secrets được cung cấp và phê duyệt.
- [ ] Mobile UI, deterministic render, accessibility review và human visual approval hoàn tất.
- [ ] Privacy/deletion workflow chỉ được triển khai bằng task/decision riêng.
