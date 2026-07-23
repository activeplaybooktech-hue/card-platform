# UC-FAM-002 — Household và vòng chăm sóc

## 1. Kiểm soát tài liệu

| Trường | Giá trị |
|---|---|
| Capability | `CAP-03` |
| Feature | `FAM-002` |
| Use Case | `UC-FAM-002` |
| Module | `MOD-IAM` |
| Priority | `P0` |
| Requirement status | `REQUIREMENT_APPROVED` |
| Implementation status | `IMPLEMENTED_BACKEND_ONLY` |
| Baseline | `IDENTITY-HOUSEHOLD-1.1` |
| Version | `1.1.0` |
| Approval source | `IDENTITY_HOUSEHOLD_BASELINE.md`; Owner Decision Register ngày `2026-07-17` |
| Business Rules | `BR-IAM-002`; `BR-IAM-004..008` |
| Authorization contract | `IH-SEC-1.0.0`; `ADR-001` |
| Backend tasks | `TASK-IH-BE-002..004`; `TASK-IH-API-002`; `TASK-IH-DB-002`; `TASK-IH-RLS-002`; `TASK-IH-EVT-002` |
| UI task | `TASK-IH-MOB-002 — NOT_STARTED` |
| Human visual approval | `PENDING` |

`OD-004..006`, phần Household/actor của `ODG-013..014` và command-permission matrix đã được phê duyệt cho baseline 1.1. Privacy retention, self-leave, ChildProfile restore và invitation delivery/resend vẫn là boundary riêng; tài liệu không tự tạo hành vi cho các phần đó.

## 2. Mục tiêu và ranh giới

Cho phép một adult account:

- tạo một Household với đúng một Owner;
- mời và quản lý người lớn khác bằng account riêng;
- cấp role/scope rõ ràng, deny-by-default;
- tạo và quản lý ChildProfile tối thiểu mà không biến trẻ thành Auth User;
- thu hồi quyền ngay theo authorization version;
- giữ mọi mutation nhạy cảm idempotent, audited và race-safe.

### Trong phạm vi backend 1.1

- Tạo/đọc/cập nhật Household và initial Owner membership.
- Tạo/đọc/accept/decline invitation một lần.
- Liệt kê, đổi role/scope và revoke membership.
- Tạo/đọc/cập nhật/archive ChildProfile.
- Explicit Caregiver scope theo từng ChildProfile.
- Audit, outbox, RLS defense-in-depth, idempotency và optimistic version guard.

### Ngoài phạm vi backend đã hoàn thành

- Delivery channel, resend và provider notification của invitation.
- Public invite-revoke operation khi chưa có OpenAPI operation được phát hành.
- Self-leave, Owner succession do mất account và ChildProfile restore.
- OwnershipRight, HouseholdAccessGrant, entitlement và offline-license policy.
- Mobile UI, deterministic render và human visual approval.

## 3. Tác nhân và quyền

| Tác nhân | Phạm vi |
|---|---|
| `ADULT_AUTHENTICATED` | Tạo Household nếu quota cho phép. |
| `R-OWNER` | Quản trị Household, member, ChildProfile và scope; không bỏ last Owner. |
| `R-COADMIN` | Quản trị trong giới hạn command matrix; không thay đổi Owner và chỉ tác động Caregiver khi matrix ghi `LIMITED`. |
| `R-CAREGIVER` | Self-only member projection và đọc ChildProfile được cấp rõ ràng; không quản trị. |
| `INVITED_ADULT` | Xem/accept/decline đúng invitation bound vào account của mình. |
| Trẻ / ChildProfile | Không role, credential, session hoặc backend permission độc lập. |
| `R-SUPPORT` / `R-SECURITY` | Không direct Household command trong Use Case này. |
| `R-AGENT` | Không grant/revoke/transfer quyền hoặc tự phê duyệt. |

Mọi authorization join actor, active membership, role, resource scope, target guard, recent-auth và authorization version tại Core API.

## 4. Trigger, điều kiện trước và kết quả

### Trigger

- Adult tạo Household.
- Owner/Co-admin mời hoặc quản lý member.
- Invited Adult xem và trả lời invitation.
- Owner/Co-admin tạo, sửa hoặc archive ChildProfile.
- Owner/Co-admin thay đổi ChildProfile scope của Caregiver.

### Điều kiện trước

- Actor có adult session hợp lệ.
- Household/membership/ChildProfile thuộc cùng aggregate khi command yêu cầu.
- Role/target mapping tồn tại trong `IH-SEC-1.0.0`.
- Recent-auth và expected version đạt theo command matrix.
- Mọi POST có idempotency/correlation headers.

### Kết quả thành công

- Household creation tạo Household và initial Owner membership trong một transaction.
- Invite acceptance consume invitation và tạo tối đa một membership.
- Role/scope/revoke tăng version và authorization version phù hợp.
- ChildProfile chỉ chứa allowlist tối thiểu và không tạo auth principal.
- Audit, outbox và idempotency outcome commit cùng mutation.

### Kết quả thất bại

- Không có Household/member/child/scope một phần.
- Không lộ dữ liệu Household khác.
- Không hạ hoặc revoke last Owner.
- Không chấp nhận invitation hết hạn, revoked, already-used hoặc sai recipient/proof.

## 5. Luồng chính

1. Adult gửi command tạo Household.
2. Core API kiểm tra quota và tạo aggregate cùng initial `ACCOUNT_OWNER`.
3. Owner/Co-admin tạo invitation với requested role và explicit child scope.
4. Invited Adult xem metadata tối thiểu qua proof/recipient binding.
5. Accept consume invitation và tạo membership atomically; decline tạo terminal outcome mà không tạo membership.
6. Owner/Co-admin liệt kê member theo projection được phép.
7. Role/scope update dùng expected version và target guard.
8. Revoke member tăng authorization version và chặn request kế tiếp.
9. Owner/Co-admin tạo hoặc cập nhật ChildProfile bằng nickname tùy chọn, age band và language mode.
10. Archive giữ lịch sử/audit và làm Caregiver read fail closed.

## 6. Luồng thay thế và ngoại lệ

- Duplicate Household/invite/child command cùng fingerprint trả original outcome.
- Same idempotency key với payload khác trả `IDEMPOTENCY_KEY_REUSED`.
- Accept/revoke race có đúng một terminal winner.
- Hai admin cập nhật cùng version có một winner; loser nhận `STALE_RESOURCE_VERSION`.
- Caregiver list member nhận `SELF_ONLY`; cross-Household target bị từ chối.
- Co-admin chỉ change/revoke Caregiver; Owner target không được phép.
- Child payload có credential, exact DOB, photo, voice, biometric hoặc free text bị từ chối trước service boundary.
- Audit/outbox failure rollback toàn bộ mutation.
- Invite delivery thất bại không tạo membership và không được tuyên bố đã gửi thành công.

## 7. Business Rules và invariant

| Rule | Áp dụng |
|---|---|
| `BR-IAM-002` | ChildProfile không có auth account hoặc credential. |
| `BR-IAM-004` | Active membership có đúng một role canonical. |
| `BR-IAM-005` | Invitation có expiry, digest và một terminal outcome. |
| `BR-IAM-006` | Revocation có hiệu lực theo committed authorization version. |
| `BR-IAM-007` | ChildProfile chỉ nhận dữ liệu tối thiểu. |
| `BR-IAM-008` | Không dùng child/session data cho quảng cáo hành vi. |

Invariant baseline:

- mỗi Household đúng một active Owner và tối đa một active Co-admin;
- tối đa bốn active Caregiver trong v1;
- mỗi account sở hữu tối đa một Household và tham gia tối đa năm Household;
- member/child/scope phải thuộc cùng Household;
- ChildProfile archive không xóa immutable audit/history.

## 8. Dữ liệu, transaction, idempotency và concurrency

- Invitation lưu token/recipient digest, không lưu plaintext proof/contact trong audit/outbox.
- ChildProfile allowlist: optional nickname, `age_band`, `language_mode`.
- Không lưu exact DOB, photo, voice, biometric, diagnosis, school, precise location hoặc unrestricted free text.
- Household create + initial membership + audit/outbox là một transaction.
- Invite consume + membership + explicit scope + audit/outbox là một transaction.
- Role/scope/revoke + authorization version + audit/outbox là một transaction.
- Child create/update/archive + version + audit/outbox là một transaction.
- Expected version và database constraints giải quyết race; retry không nhân đôi side effect.

Retention/archive duration cuối cùng vẫn theo Privacy decisions; backend slice chỉ bảo toàn record/audit và fail closed.

## 9. Contract mapping

### OpenAPI 1.1

- `createFamily`, `getFamily`, `updateFamily`
- `createFamilyInvite`, `getFamilyInvite`, `acceptFamilyInvite`, `declineFamilyInvite`
- `listFamilyMembers`, `updateFamilyMember`, `revokeFamilyMember`
- `createFamilyChildProfile`, `getFamilyChildProfile`, `updateFamilyChildProfile`, `archiveFamilyChildProfile`

`initiateFamilyOwnershipTransfer`, `acceptFamilyOwnershipTransfer` và support owner recovery là released boundaries nhưng không thuộc runtime completion claim của `TASK-IH-BE-002..004`.

### Event schemas

- `HouseholdChanged.v1`
- `HouseholdInviteChanged.v1`
- `MembershipChanged.v1`
- `ChildProfileChanged.v1`

### Errors

`FAMILY_ACCESS_DENIED`, `FAMILY_MEMBER_LIMIT`, `FAMILY_INVITE_EXPIRED`, `FAMILY_INVITE_REVOKED`, `FAMILY_INVITE_ALREADY_USED`, `FAMILY_LAST_OWNER_REQUIRED`, `FAMILY_CHILD_SCOPE_INVALID`, `CHILD_PROFILE_MINIMUM_DATA`, `AUTH_RECENT_LOGIN_REQUIRED`, `IDEMPOTENCY_KEY_REUSED`, `STALE_RESOURCE_VERSION`, `AUDIT_WRITE_FAILED`.

## 10. Audit, telemetry và NFR

- Audit chứa actor/subject/resource opaque IDs, before/after allowlisted role/scope/version, authorization decision và correlation.
- Audit/outbox không chứa invite proof, recipient raw value, nickname hoặc raw child fields.
- Telemetry không chứa nickname, child free text hoặc cross-Household identifier.
- Unknown role/target mapping và stale authorization version fail closed.
- Revoked membership bị từ chối ngay tại protected request tiếp theo.
- Core API là business boundary; client không direct PostgREST.

## 11. UI/state requirement

Các Screen Requirement canonical: `F-007`, `F-008`, `F-009`, `F-010`, `F-037`, `F-038`, `F-039`, `F-040`, `F-054` trong `screens/`.

- Plane/layer: `PARENT / TRUST`.
- Screen/state/prototype/render hiện hữu giữ nguyên evidence thật.
- Màn/state chưa có renderer tiếp tục `NOT_STARTED` hoặc blocker tương ứng.
- Không tạo screenshot, visual baseline hoặc human approval trong backend documentation close-out.
- Human visual approval tiếp tục `PENDING`.

### Emotional and trust boundary

Người lớn phải thấy rõ ai đang có quyền, hồ sơ nào được chia sẻ, điều gì sẽ thay đổi và điều gì vẫn giữ nguyên. Không có upsell khi đạt member limit, không urgency giả, không dùng child data ngoài mục đích chăm sóc đã duyệt.

## 12. Acceptance và traceability

- Canonical feature: `tests/acceptance/01_identity_household/UC-FAM-002_household_care_circle.feature`.
- Backend evidence: `services/core_api/src/household/`, `services/core_api/test/household.http.test.ts`.
- Data/RLS evidence: `supabase/migrations/`, `supabase/tests/`.
- Runtime/race evidence: `tests/integration/identity-runtime.test.ts`.
- Package trace: `tasks/identity_household/TRACEABILITY_UPDATE.md`.

Scenario bắt buộc bao gồm duplicate create, accept/revoke race, stale member update, last-owner denial, cross-Household denial, child allowlist rejection, child-has-no-auth-row, Caregiver scope denial/allow, archive behavior và audit/outbox rollback.

## 13. Definition of Ready và Definition of Done

### Requirement/backend readiness

- [x] Baseline 1.1, Owner Decisions, permission matrix và ADR được duyệt.
- [x] OpenAPI/error/event/state/data contracts được version hóa.
- [x] Child-data allowlist và RLS boundary có negative acceptance.

### Backend completion

- [x] `TASK-IH-BE-002..004` và dependency API/DB/RLS/EVT được triển khai.
- [x] Unit, contract, integration, RLS, race và privacy tests có evidence.
- [x] Không có child auth principal, cross-Household disclosure hoặc plaintext invite proof.

### Downstream completion

- [ ] Invitation delivery/resend và public invite revoke chỉ triển khai sau contract/task riêng.
- [ ] Self-leave, ChildProfile restore, privacy retention và owner-recovery execution chỉ theo decision/task riêng.
- [ ] Mobile UI, deterministic render, accessibility review và human visual approval hoàn tất.
