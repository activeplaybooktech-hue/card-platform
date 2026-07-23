# Biên bản close-out requirement — Identity & Household 1.1

## 1. Kiểm soát tài liệu

| Trường | Giá trị |
|---|---|
| Mã rà soát | `BA-REV-IH-002` |
| Ngày | `2026-07-23` |
| Module | Identity & Household |
| Use Case | `UC-FAM-001`; `UC-FAM-002`; `UC-FAM-003` |
| Baseline | `IDENTITY-HOUSEHOLD-1.1` |
| Trạng thái requirement | `REQUIREMENT_APPROVED` |
| Trạng thái backend | `TASK-IH-BE-001..005 — IMPLEMENTED_BACKEND_ONLY` |
| Trạng thái UI | `NOT_STARTED / PENDING_HUMAN_REVIEW` theo từng Screen Requirement |
| Kết luận | `DOCUMENTATION_CLOSEOUT_COMPLETE_BACKEND_ONLY` |

Biên bản này ghi nhận việc đồng bộ tài liệu với baseline và implementation evidence đã tồn tại. Nó không tạo Product Owner approval mới, không phê duyệt UI/visual baseline và không mở rộng hành vi ngoài các task đã duyệt.

## 2. Kết luận

Bộ requirement của module đã được chuẩn hóa về một nguồn canonical:

- `Identity_Household_FRS.md` là FRS 1.1;
- ba Use Case canonical nằm trực tiếp tại `docs/requirements/01_identity_household/`;
- ba bản `0.1`/`DRAFT` trùng ID trong `use-cases/` đã bị loại bỏ;
- ba acceptance feature `@draft` ở đường dẫn cũ đã bị loại bỏ;
- canonical acceptance nằm tại `tests/acceptance/01_identity_household/`;
- Programme Use Case Index và traceability dùng cùng đường dẫn canonical;
- API, data, event, error và state matrix phân biệt rõ `RELEASED/IMPLEMENTED`, `PARTIAL_RELEASED_BOUNDARY` và `DEFERRED`.

Backend completion không được dùng để suy ra UI completion. Screen Requirements, prototype/render, accessibility review và human visual approval giữ nguyên trạng thái thật.

## 3. Artefact sau close-out

| Artefact | Kết quả |
|---|---|
| `Identity_Household_FRS.md` | Version `1.1.0`; status `REQUIREMENT_APPROVED` và implementation `IMPLEMENTED_BACKEND_ONLY` |
| `IDENTITY_HOUSEHOLD_BASELINE.md` | Ghi rõ vocabulary và canonical-source rule |
| `UC-FAM-001_adult_account_lifecycle.md` | Một source canonical; backend `TASK-IH-BE-001` |
| `UC-FAM-002_household_care_circle.md` | Một source canonical; backend `TASK-IH-BE-002..004` |
| `UC-FAM-003_device_session_trust.md` | Một source canonical; backend `TASK-IH-BE-005` |
| `API_Gap_Matrix.csv` | 30 mapping; released operation được đối chiếu OpenAPI 1.1 |
| `Business_Rules.csv` | 32 mapping; approved và deferred boundary được phân biệt |
| `Data_Impact_Matrix.csv` | 17 mapping; runtime entity và deferred workflow được phân biệt |
| `Error_Catalogue.csv` | 37 mapping; legacy `TBD_*` được thay bằng released code hoặc deferred thật |
| `Event_Matrix.csv` | 29 mapping; released event family và future workflow được phân biệt |
| `Screen_States.csv` | 24 mapping; backend contract status cập nhật nhưng UI vẫn pending |
| `State_Transitions.csv` | 39 mapping; released state contract và deferred transition được phân biệt |
| `Identity_Household_Traceability.csv` | 25/25 coverage item dùng canonical paths |
| Canonical Gherkin | 71 scenario: `5 + 61 + 5` |

## 4. Authority và implementation boundary

### Đã duyệt và triển khai backend

- Passkey primary/email OTP fallback qua provider-neutral seam.
- Recent-auth TTL/action matrix của Identity/Household.
- Household/member/device quota và Household Owner/Co-admin invariant.
- Core-API-only authorization với `IH-SEC-1.0.0`; RLS defense-in-depth.
- Identity challenge/recovery/factor/logout.
- Household/invitation/membership/ChildProfile.
- Device/session inventory, registration và revocation.
- Idempotency, correlation, audit, transactional outbox và negative/race tests.

### Released contract nhưng cần follow-on runtime riêng

- Owner transfer/support recovery operations.
- Public invitation revoke operation chưa có trong OpenAPI 1.1 dù domain race boundary có evidence.
- Trust elevation từ `UNTRUSTED` qua provider seam.
- Outbox publisher/consumer deployment, production rate limiter và provider adapters.

### Deferred ngoài backend completion

- Privacy deletion, retention, legal hold và entitlement disposition.
- Member self-leave và ChildProfile restore.
- Shared Household Device Mode.
- Concurrent-use lease.
- New-device notification delivery/action workflow.
- Offline grace duration.
- Mobile UI và human visual approval.

## 5. Kiểm tra nhất quán đã thực hiện

| Kiểm tra | Kết quả |
|---|---|
| CSV parse/count | PASS: 8 matrix/trace CSV parse được; số dòng đúng và primary ID duy nhất |
| Canonical Use Case | PASS: đúng ba file `UC-FAM-001..003`; không còn file trùng trong `use-cases/` |
| Canonical acceptance | PASS: đúng ba functional feature tại `tests/acceptance/01_identity_household/`; visual feature giữ thư mục `ui/` riêng |
| Programme Index paths | PASS: requirement và Gherkin path của cả ba Use Case tồn tại |
| Traceability paths | PASS: 25/25 row trỏ tới requirement/feature tồn tại |
| OpenAPI mapping | PASS: 30/30 row chỉ dùng operationId tồn tại hoặc marker deferred rõ |
| State contract mapping | PASS: released rows khớp `contracts/state-transitions/identity-household-1.0.csv`; future rows ghi `NOT_IN_RELEASED_RUNTIME` |
| UI approval integrity | PASS: không screen/visual nào bị chuyển thành `APPROVED` |

Các gate formatter, UTF-8/mojibake, contract test và final diff được chạy tại commit close-out; kết quả command là bằng chứng thực thi, không phải human visual approval.

## 6. Quy tắc duy trì

1. Không tạo lại thư mục `use-cases` cũ bên dưới requirement Identity & Household.
2. Mỗi Use Case ID chỉ có một canonical requirement file.
3. Contract đã phát hành dùng `RELEASED_*`; runtime đã có evidence dùng `IMPLEMENTED_BACKEND_ONLY`.
4. Boundary chưa đủ contract/runtime phải dùng `PARTIAL_RELEASED_BOUNDARY`, `DEFERRED_OWNER_DECISION` hoặc trạng thái chuyên biệt tương đương.
5. Không dùng backend completion để nâng trạng thái screen, render hoặc human approval.
6. Mọi thay đổi hành vi mới phải đi qua versioning, compatibility analysis và task riêng.
