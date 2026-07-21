# Ownership & Entitlement — Functional Requirement Specification

- Status: `APPROVED`
- Baseline: `OWNERSHIP-ENTITLEMENT-1.0`
- Approved by: `Product Owner`
- Security reviewer: —
- BA reviewer: —
- Approval date: —
- Phase: `PHASE_1_AND_PHASE_2_DOCUMENTATION`
- Capability: `CAP-06; CAP-07`
- Feature: `ENT-001`
- Canonical Use Case: `UC-ENT-001`
- Module owner: `MOD-ENT`
- Dependencies: `MOD-IAM; MOD-PHYSICAL; MOD-COMMERCE; MOD-PACK; MOD-AUDIT`
- Requirement owner: `Product Owner`
- Security and privacy reviewers: `Security Owner / Privacy Owner — release gate pending`
- Last updated: `2026-07-21`
- Visual scope: `P0_BATCH_A_COMPLETE_PENDING_HUMAN_VISUAL_REVIEW`
- Production implementation: `NOT AUTHORIZED BY THIS DOCUMENTATION TASK`

## 1. Purpose

Đặc tả ranh giới domain và hành vi nghiệp vụ có thể kiểm thử cho quyền sở hữu của người lớn, quyền truy cập của Household, cách resolve Effective Entitlement, kích hoạt pack vật lý và các lifecycle gồm Subscription, Gift, Transfer, Offline License, Mandatory Remedy/Chargeback, Recall và Support Adjustment. Tài liệu không thiết kế schema database cuối cùng, migration hoặc RLS và không triển khai production runtime. OpenAPI/event schema 1.2 được phát hành dưới dạng versioned implementation candidate; visual evidence là review candidate và chưa phải human-approved baseline.

Tài liệu này áp dụng 25 quyết định module đã được Product Owner phê duyệt và chín dependency P0 được Product Owner ký provisional ngày `2026-07-21`. Quyết định provisional là baseline có thể kiểm thử; release vẫn phải qua co-sign được nêu trong decision record. Human visual approval không được suy ra từ phê duyệt requirement.

## 2. Source precedence

1. Non-negotiable constraints trong root `AGENTS.md` và `docs/requirements/AGENTS.md`.
2. Owner Decision đã được phê duyệt và ADR được chấp nhận.
3. Functional Requirement đã được phê duyệt và Business Rules canonical.
4. Versioned contract, Event Catalogue và Data Dictionary.
5. Final Production Specification cho production context.
6. Programme maps, architecture notes và traceability làm nguồn dẫn xuất; không tự supersede Owner Decision đang mở.

Nguồn Phase 1 chính gồm `IDENTITY-HOUSEHOLD-1.1`, `Identity_Household_Entitlement_Architecture.md`, `Physical_Pack_Ownership_and_Anti_Sharing.md`, Business Rules, Role/Permission Matrix, Error Catalogue, State Transition Matrix, OpenAPI 1.1, Event Catalogue, Data Dictionary, Owner Decision Register, ODG-003, Test Catalogue và Initial Traceability Matrix.

## 3. Domain model bắt buộc

```text
PersonAccount
├── OwnershipRight
└── HouseholdMembership
    └── Household

OwnershipRight
└── HouseholdAccessGrant
    └── Household

HouseholdAccessGrant
└── Effective Entitlement
    └── Adult Member / Device / ChildProfile scope
```

Các invariant:

- `PersonAccount` khác `Household`.
- `OwnershipRight` thuộc adult `PersonAccount` trong consumer baseline theo `OD-014` đã được Product Owner phê duyệt ngày `2026-07-20`; B2B/school nằm ngoài phạm vi và cần mô hình riêng.
- `OwnershipRight` khác `HouseholdAccessGrant`.
- `HouseholdMembership` không tạo, chuyển hoặc chứng minh ownership.
- Thu hồi membership hoặc rời Household không xóa OwnershipRight của người mua.
- Household chỉ nhận quyền sử dụng thông qua HouseholdAccessGrant.
- Effective Entitlement là kết quả resolve có nguồn và phạm vi, không phải tên khác của OwnershipRight.
- `ChildProfile` là dependent profile, không phải Auth User và không thể sở hữu hoặc claim pack.
- Public Card ID chỉ định danh; không cấp paid entitlement và không phải proof of ownership.

## 4. Phase 1 scope

### In scope

- Ownership Center/query requirements ở mức domain, không tạo UI.
- OwnershipRight lifecycle cốt lõi.
- HouseholdAccessGrant lifecycle cốt lõi.
- Effective Entitlement resolution cho adult member, device và ChildProfile scope.
- Pack activation bằng Private Pack Activation Secret.
- Idempotency, concurrency, locking và transaction boundary của claim.
- Business Rules, State Machines, Error Catalogue, Owner Decision Gaps và traceability nền.
- Audit, privacy, anti-sharing và negative-security requirements.

### Out of scope

- Subscription, Gift, Ownership Transfer, Offline License, Mandatory Remedy/Chargeback, Recall compensation và Support Adjustment hoàn chỉnh ở requirement/contract layer; production runtime thuộc task triển khai riêng.
- Gherkin cho toàn bộ 10 subflow được validate ở requirement layer; production step implementation thuộc task runtime riêng.
- Visual ngoài scope/decision đã được duyệt và human visual approval; Visual Batch A hiện tại chỉ là BA review candidates và vẫn `PENDING`.
- Production API, OpenAPI changes, database schema, migration, RLS, application code, provider integration, push hoặc merge.

## 5. Actors and authorization boundary

| Actor | Phase 1 capability | Constraint |
|---|---|---|
| `ADULT_AUTHENTICATED` | Xem OwnershipRight thuộc chính PersonAccount; khởi tạo activation; quản lý grant khi owner/resource guard và policy đều cho phép | PersonAccount binding được suy ra từ phiên server-side; recent auth cho activation; không dùng Household role làm ownership proof |
| `R-OWNER` | Quản trị Household theo Identity baseline | Chỉ là Household role; không tự cấp quyền đọc, claim, transfer hoặc quản lý OwnershipRight |
| `R-COADMIN` | Xem và tạo proposal thay đổi access | Owner PersonAccount phải xác nhận mọi create/change/revoke; Co-admin không tự apply |
| `R-CAREGIVER` | Dùng effective entitlement trong membership/child scope | Không sở hữu, claim, transfer hoặc mở rộng scope |
| `R-SUPPORT` | Xem dữ liệu đã che và mở dispute theo workflow | Không direct grant/override ownership |
| `R-SECURITY` | Điều tra tín hiệu rủi ro theo least privilege | Không direct grant/transfer ownership |
| `R-AGENT` | Không có command thay đổi quyền | DENY grant, revoke, transfer, mandatory-remedy apply và approve |
| Allowlisted service identity | Thực hiện transaction hoặc publish outbox đã định nghĩa | Deny unknown command; không dùng shared credential |
| `ChildProfile` | Không phải actor xác thực | Chỉ là scope phụ thuộc |

Core API là business authorization boundary. UI visibility không cấp quyền. RLS phải tiếp tục bật như defense-in-depth, nhưng Phase 1 không sửa RLS.

## 6. Domain concept catalogue

Đây là logical impact model, không phải database schema cuối cùng.

| Concept | Stable ID requirement | Lifecycle/state | Mutable fields | Immutable fields | Source of truth | Retention class | Audit |
|---|---|---|---|---|---|---|---|
| PersonAccount | Opaque account UUID | Theo Identity baseline | Adult profile allowlist, authorization version | Account ID, account kind | `MOD-IAM` | Theo Identity/Privacy policy | Mọi thay đổi nhạy cảm |
| Household | Opaque Household UUID | Theo Identity baseline | Name/settings allowlist, version | Household ID, creation provenance | `MOD-IAM` | Theo Household policy | Governance changes |
| HouseholdMembership | Opaque membership UUID | PENDING/ACTIVE/REVOKED theo Identity baseline | Role, child scope, status, version | PersonAccount ID, Household ID, creation provenance | `MOD-IAM` | Audit/authorization retention | Role/scope/revoke bắt buộc |
| ChildProfile | Opaque child UUID | ACTIVE/ARCHIVED | Nickname optional, age band, language mode | Household binding, creation provenance | `MOD-IAM` | Theo Privacy/Identity schedule; ownership transfer không mang dữ liệu này | Create/update/archive |
| OwnershipRight | Opaque ownership UUID | Xem §10 | State, current version và policy-governed metadata | Ownership ID, owner PersonAccount ID, product/pack provenance, original grant source/time | `MOD-ENT` | Active + 24 tháng cho non-accounting record; accounting classification theo Legal schedule | Mọi transition |
| HouseholdAccessGrant | Opaque grant UUID | Xem §10 | State, Household binding qua controlled transition, scope/version | Grant ID, source OwnershipRight ID, creation provenance | `MOD-ENT` | Theo ownership và privacy policy | Create/change/revoke/expire |
| Entitlement | Opaque resolution/reference ID nếu materialized | Derived availability result | Không là independent mutable right | Source references, snapshot/version và evaluated-at | `MOD-ENT` resolver | Bounded cache; authoritative facts ở source/ledger | Decision/audit theo command; read telemetry tối thiểu |
| EntitlementSource | Stable source type + opaque source ID | ACTIVE/INACTIVE theo source | Source state/version | Source type, source ID, provenance | Module sở hữu nguồn | Theo source | Mọi state-changing source event |
| EntitlementLedgerEntry | Append-only ledger UUID | Terminal append-only entry | Không update/delete; correction là entry mới | Actor, action, resource, before/after allowlist, source, time, correlation/idempotency refs | `MOD-ENT/MOD-AUDIT` | Accounting entry 10 năm khi được Legal phân loại; non-accounting theo source + 24 tháng | Chính là audit evidence |
| PackInstance | Opaque pack UUID/serial mapping | Xem §10 | Claim/recall/retire state và version | Manufacturing identity, edition/batch provenance | Manufacturing identity: `MOD-PHYSICAL`; credential/claim state: `MOD-ENT`; recall provenance: `MOD-SAFETY` event | Physical provenance retention | Sale/claim/recall/transfer transitions |
| PackActivationCredential | Opaque credential UUID | ISSUED/ACTIVE/CONSUMED/REVOKED/EXPIRED/REPLACED | State, attempts/risk metadata, consumed reference | Pack binding, HMAC algorithm/version, issued provenance | `MOD-ENT` | Terminal + 24 tháng; raw secret never stored | Verify outcome; không ghi secret |
| DeviceRegistration | Opaque device UUID | Theo Identity baseline | Trust/revoke state và authorization version | Account/device binding | `MOD-IAM` | Device policy | Register/trust/revoke |
| AuditRecord | Append-only audit UUID | APPENDED/CORRECTED_BY_NEW_ENTRY | Không update/delete bởi app actor | Actor/resource/action/outcome/time/evidence refs | `MOD-AUDIT` | Theo classified Legal/Security schedule; legal hold có owner/review/release event | Bản thân record |

`Subscription`, `OfflineLicense`, `OwnershipTransfer`, `GiftClaim`, `Recall`, `MandatoryRemedyAdjustment` và `SupportAdjustment` có lifecycle requirement trong baseline RC1. Persistence vật lý, migration và runtime implementation chưa được quy định bởi FRS này.

## 7. OwnershipRight requirements

1. Account-bound D2C tạo OwnershipRight `PENDING` từ verified payment và `ACTIVE` sau fulfillment; anonymous retail/gift chỉ tạo `ACTIVE` qua private activation; allowlisted digital-only tạo `ACTIVE` từ verified fulfillment.
2. Tạo OwnershipRight phải idempotent theo business intent và unique business source; retry không tạo quyền trùng.
3. OwnershipRight không mang Household role và không bị xóa khi membership thay đổi.
4. OwnershipRight phải giữ provenance đủ để giải thích nguồn `purchased`, `physical twin`, `gift` hoặc nguồn được duyệt khác mà không lộ provider secret.
5. Không update đè lịch sử. Mọi thay đổi tạo EntitlementLedgerEntry và audit/outbox trong cùng transaction critical.
6. Nếu audit/outbox bắt buộc không commit được, command thay đổi ownership phải fail closed và không có partial effect.
7. Agent, caregiver, ChildProfile, public identifier và client-provided role claim không được tạo OwnershipRight.
8. Consumer v1 không có voluntary/change-of-mind refund. Mandatory remedy/correction, chargeback, recall và transfer dùng lifecycle Phase 2 đã ký; Phase 1 không tự áp dụng financial effect.

## 8. HouseholdAccessGrant requirements

1. Grant phải tham chiếu đúng một OwnershipRight và một Household.
2. Grant không thay đổi owner PersonAccount của OwnershipRight.
3. Mỗi OwnershipRight có tối đa một HouseholdAccessGrant active; không silent auto-grant. Co-admin chỉ read/propose, Owner PersonAccount xác nhận mọi mutation.
4. Chỉ actor được backend authorize mới tạo, thay đổi hoặc thu hồi grant; UI không phải enforcement point.
5. Membership ACTIVE và child scope hợp lệ là điều kiện sử dụng, không phải điều kiện tồn tại ownership.
6. Thu hồi membership làm người đó mất effective access sau khi authorization/revocation version có hiệu lực, nhưng không xóa grant của Household hoặc ownership của purchaser.
7. Thu hồi grant làm các effective entitlement phụ thuộc grant trở thành unavailable; hành vi offline chi tiết thuộc Phase 2.
8. Grant change phải idempotent, version-guarded và audit/outbox atomic.

## 9. Effective Entitlement resolution

Resolver là read/evaluation boundary deny-by-default.

### Inputs tối thiểu

- Authenticated PersonAccount hoặc allowlisted service identity.
- Target Household, membership và child scope khi áp dụng.
- DeviceRegistration và authorization/revocation versions khi áp dụng.
- OwnershipRight, HouseholdAccessGrant và mọi EntitlementSource liên quan.
- Pack/product recall or availability signal đã được phát hành.
- Evaluation time và policy version server-side.

### Resolution rules

1. Xác thực actor và resource scope trước khi xác nhận resource tồn tại.
2. Chỉ xét OwnershipRight và HouseholdAccessGrant ở state cho phép.
3. Adult member phải có membership ACTIVE trong Household nhận grant.
4. ChildProfile phải thuộc Household và nằm trong scope được actor hiện tại phép dùng.
5. Device không tự tạo quyền; device chỉ là một guard hoặc delivery scope.
6. Nhiều source có thể cùng tồn tại. Một source hết hiệu lực không được làm mất quyền còn được cấp bởi source khác.
7. Kết quả phải nêu source category, effective scope, availability và expiry/revalidation signal nếu có; không trả raw secret, claimant identity hoặc internal risk details.
8. Resolver dùng source-specific merge matrix: đánh giá từng source độc lập; scoped safety/recall deny chỉ override đúng resource/capability bị ảnh hưởng; unknown conflict deny capability bị ảnh hưởng nhưng không xóa hoặc thu hồi source độc lập khác. Compensation vẫn thuộc Phase 2.
9. Resolver không tạo side effect, không transfer ownership và không tự grant access.
10. Cache phải gắn source/policy/authorization/revocation version; invalidation implementation thuộc task sau.

Ma trận xác định áp dụng tại `Effective_Entitlement_Merge_Matrix.csv`. Mọi nguồn được tính trên một immutable evaluation snapshot; unknown/conflicting fact deny đúng capability bị ảnh hưởng, không xóa hoặc suppress nguồn hợp lệ độc lập. B2B/school được đánh dấu rõ là ngoài consumer v1 thay vì trở thành nhánh ngầm.

## 10. Pack activation requirements

### Preconditions

- Actor là adult được backend authorize và có recent authentication theo server-side policy.
- Command có `Idempotency-Key`, `X-Correlation-ID` và intent/resource binding.
- Private Pack Activation Secret được truyền qua kênh bảo mật, không được lưu/log/analytics/screenshot.
- Public Card ID không được chấp nhận ở trường activation secret.

### Atomic flow

1. Chuẩn hóa input theo format cho phép mà không ghi plaintext vào log.
2. Rate-limit theo policy server-side; không hard-code threshold trong client.
3. Tính HMAC/hash bằng algorithm/version được duyệt và tìm credential theo digest/index an toàn.
4. Khóa hoặc dùng compare-and-set trên credential/PackInstance để chỉ một claimant thắng.
5. Xác minh credential active, chưa consumed, đúng PackInstance và pack/edition/batch không bị recall hoặc ineligible.
6. Kiểm tra idempotency record và ownership business uniqueness.
7. Tạo hoặc trả về OwnershipRight idempotent cho claimant PersonAccount.
8. Chỉ tạo initial HouseholdAccessGrant khi authenticated adult owner xác nhận rõ một target Household hợp lệ và không tồn tại grant active khác; nếu không, chỉ tạo hoặc trả OwnershipRight. Không silent auto-grant.
9. Mark credential consumed và PackInstance claimed, append ledger, audit và outbox trong một transaction critical.
10. Chỉ trả success sau commit. Response không trả secret, digest, claimant khác hoặc internal risk data.

### Concurrency and recovery

- Hai claimant đồng thời: đúng một transaction commit; loser nhận generic claimed/conflict response và không biết claimant.
- Retry cùng account/cùng intent sau timeout: trả committed outcome, không tạo ownership/grant/event thứ hai.
- Cùng idempotency key nhưng intent khác: fail conflict, không side effect.
- Failure trước commit hoặc audit/outbox failure: rollback toàn bộ.
- Secret đã claim bởi chính account: trả idempotent success hoặc stable already-self outcome theo contract tương lai, không tạo bản ghi trùng.
- Secret đã claim bởi account khác: generic dispute path, không xác nhận danh tính hoặc Household.

## 11. State-machine contract

`State_Transitions.csv` phát hành 111 transition thuộc 10 state machine với actor, guard, side effect, event, audit, idempotency và invalid-transition recovery. Đây là approved requirement baseline hoặc signed provisional dependency; production behavior chỉ có hiệu lực sau khi runtime implementation và release gates tương ứng hoàn tất.

Mỗi transition phải có actor, trigger, guard, transaction side effects, event gap, audit, idempotency, invalid-transition behavior và approval status.

## 12. Error contract

Phase 1 phát hành module-local `Error_Catalogue.csv`. Error response phải:

- dùng message tiếng Việt bình tĩnh, không lộ mã nội bộ trên UI;
- nói điều đã xảy ra, bước tiếp theo và điều gì chưa thay đổi;
- không phân biệt claimant khác bằng danh tính, email, số điện thoại, Household hoặc thời gian claim chính xác;
- không echo secret, digest hoặc public identifier đầy đủ;
- fail closed khi recent-auth, authorization, audit hoặc transaction guard thất bại;
- ánh xạ retryable và support-case requirement rõ ràng.

## 13. Privacy, security and anti-sharing

- Private secret tối thiểu 128-bit theo nguồn hiện hành, unique per PackInstance và one-time.
- Server chỉ lưu HMAC/hash; algorithm/key version được quản lý ngoài domain data.
- Không plaintext trong database row, audit, log, analytics, trace, fixture hoặc screenshot.
- Không lưu camera frame mặc định; visual work không thuộc Phase 1.
- Recent auth, rate limit, replay protection và concurrent claim guard thực thi server-side.
- Public Card ID, IP, GPS, device name hoặc possession of a screenshot không là ownership proof.
- Support không được impersonate claimant hoặc direct override; break-glass không grant ownership.
- Agent không grant, revoke, transfer, áp dụng mandatory remedy hoặc approve rights.
- Không tiết lộ danh tính người đã claim pack cho requester khác.
- Requester, Support và Security phải dùng projection allowlist tách biệt; xem `Security_Privacy_Control_Matrix.csv`.

## 14. Audit and telemetry

Mọi mutation ownership/grant/claim phải ghi:

- opaque actor và service identity;
- command/action và outcome;
- resource IDs và allowlisted before/after state;
- policy, resource, authorization và revocation versions khi áp dụng;
- idempotency reference và correlation ID;
- provenance/source reference;
- reason category allowlist, không raw free text hoặc secret.

Operational telemetry không được thay thế audit. Product analytics consent vẫn theo Owner Decision hiện hành; Phase 1 không thêm analytics event canonical.

Resolver read/audit rule:

- mọi Support/Security/operator read nhạy cảm và mọi cross-scope denial phải ghi actor/service, purpose/case, resource category, outcome, policy/authorization/revocation version và correlation ID;
- ordinary successful family reads chỉ dùng telemetry tối thiểu trừ khi security policy đánh dấu privileged/risk event;
- không ghi raw ChildProfile scope, claimant identity, source payload hoặc secret vào audit/telemetry;
- repeated enumeration/denial signal được aggregate theo pseudonymous subject/risk category, không theo raw identifier người dùng nhập.

## 15. Non-functional requirements

- Atomicity: claim và mọi critical evidence cùng commit hoặc cùng rollback.
- Consistency: unique claim/ownership source và expected-version guard.
- Idempotency: deterministic replay outcome; conflict khi key bị tái dùng khác intent.
- Availability: retryable failure không tạo partial right.
- Privacy: data minimization và non-enumeration.
- Security: deny-by-default, least privilege, recent auth và secret hygiene.
- Observability: correlation xuyên transaction/outbox nhưng không chứa secret.
- Performance: resolver p95 mục tiêu `250 ms` trong vùng, command synchronous acknowledgement p95 `2 s`; workflow dài trả status reference. Activation throttling dùng policy 10/20 failures per 24h đã duyệt, không hard-code/lộ trong client.
- Compatibility: mọi contract/data change tương lai phải versioning và compatibility analysis.

## 16. Phase 1 Use Case documents

- `use-cases/UC-ENT-001__OE-SF-001_ownership_lifecycle.md`
- `use-cases/UC-ENT-001__OE-SF-002_pack_activation.md`
- `use-cases/UC-ENT-001__OE-SF-003_household_access.md`

Ba subflow dùng chung canonical `UC-ENT-001`; không tạo canonical Use Case ID mới.

## 17. Owner Decision status and release gates

- `OD-014`: `APPROVED` ngày `2026-07-20` — consumer owner là adult PersonAccount; Household chỉ là access target. B2B/school chưa được quyết định.
- `OE-ODG-003`: `APPROVED` ngày `2026-07-20` — tối đa một HouseholdAccessGrant active, không silent auto-grant.
- `OE-ODG-009`: `APPROVED` ngày `2026-07-20` — source-specific merge matrix với scoped safety deny.
- 22 decision trong `OWNERSHIP_ENTITLEMENT_22_DECISIONS_RECORD_2026-07-21.md`: `APPROVED_PRODUCT_OWNER_2026-07-21`.
- `OD-007/008/009/010/011/013/038/041` và `OE-ODG-021`: `PROVISIONAL_PRODUCT_OWNER_SIGNED_2026-07-21` cho dependency P0 của baseline này.
- Module decision register có `34` decision rows: `25 APPROVED`, `9 PROVISIONAL_SIGNED`, `0 OPEN`.

Product Owner status được ghi theo direct task directive. Legal/Privacy/Security/Finance/Safety/Operations co-sign được giữ là release gate, không bị Codex giả lập.

## 18. Traceability foundation

Chuỗi Phase 1:

`CAP-06/CAP-07 → ENT-001 → UC-ENT-001 + OE-SF-* → BR-* → state transition → error → current API/event/data gap → BA acceptance Gherkin → authorized documentation task; production task pending authority`.

Trace được ghi tại `docs/traceability/Ownership_Entitlement_Traceability.csv`. Quan hệ giữa `UC-ENT-001` của module và `UC-ENT-002` trong Initial Traceability được ghi rõ tại `docs/traceability/Ownership_Entitlement_Use_Case_Alias_Map.csv`. Functional Gherkin bao phủ cả 10 subflow; P0 visual trace bao phủ đủ 15 state mỗi screen và giữ human visual gate `PENDING`. Production runtime implementation vẫn cần approved implementation task.

## 19. Definition of Ready for Phase 1 review

- Domain distinctions không gộp PersonAccount, Household, Membership, OwnershipRight và AccessGrant.
- Ba subflow có đủ metadata, flow, authorization, data, transaction, idempotency, concurrency, error, audit, NFR và traceability.
- Business Rules quan trọng có ID trong CSV.
- State transition và error rows parse được, có guard, recovery, idempotency và decision status resolved/provisional-signed.
- Owner Decision P0 không còn OPEN trong baseline module.
- UTF-8 strict, CSV parse và mojibake checks đạt.

## 20. Definition of Done for Phase 1

- FRS và 10 subflow hoàn chỉnh ở trạng thái `APPROVED`, baseline `OWNERSHIP-ENTITLEMENT-1.0`.
- Phase 1 catalogues và traceability nền tồn tại, liên kết đúng file thật.
- P0 BA prototype/PNG/manifest nằm trong visual overlay, đủ state áp dụng và giữ human approval `PENDING` trung thực.
- Versioned contract candidate/compatibility/ADR tồn tại; production migration/RLS/runtime code không được suy ra từ candidate.
- Gherkin và traceability validators đạt; closure review không tự approve production hoặc visual baseline.

## 21. Phase 2 scope

### In scope

- Subscription lifecycle và quan hệ với owned digital core.
- Gift purchase/invitation/claim với recipient privacy.
- Ownership transfer request, verification, offer, acceptance và completion ở mức requirement draft.
- Signed OfflineLicense, refresh, expiry, revoke và replacement semantics.
- Mandatory-remedy/chargeback adjustment không update đè ownership history.
- Pack/product/content recall và entitlement enforcement.
- Support adjustment proposal, independent approval và break-glass boundaries.
- Business Rules, State Transitions, Error Catalogue, API/Event/Data Impact/Permission matrices và traceability nền tương ứng.

### Out of scope

- Production provider onboarding, migration, RLS và runtime code; repository hiện chưa có application/service/database bootstrap.
- Human visual approval hoặc production visual-regression baseline; reviewer thật phải thực hiện gate.
- B2B/school organization ownership; consumer v1 dùng PersonAccount.

## 22. Cross-lifecycle invariants for Phase 2

- Subscription, Gift invitation, OfflineLicense, MandatoryRemedyAdjustment, Recall và SupportAdjustment không phải OwnershipRight.
- Hết Subscription hoặc OfflineLicense không xóa owned digital core.
- Gift chưa claim không cấp recipient access; claim thành công phải gắn đúng recipient PersonAccount và không lộ Household người nhận cho purchaser.
- Transfer chỉ thay đổi ownership qua workflow được duyệt; không được mô phỏng bằng đổi HouseholdAccessGrant.
- Mandatory remedy/chargeback/recall không xóa ledger hoặc provenance; mọi effect là transition/adjustment có audit.
- OfflineLicense phải signed, scoped, expiring và gắn revocation version; cache/device possession không cấp ownership.
- Support chỉ tạo proposal/case; ownership-impacting adjustment cần workflow được phép và không do Agent approve.
- Mọi command critical phải idempotent, correlation-aware, version-guarded và audit/outbox atomic.

## 23. Phase 2 subflow documents

- `use-cases/UC-ENT-001__OE-SF-004_subscription.md`
- `use-cases/UC-ENT-001__OE-SF-005_gift.md`
- `use-cases/UC-ENT-001__OE-SF-006_transfer.md`
- `use-cases/UC-ENT-001__OE-SF-007_offline_license.md`
- `use-cases/UC-ENT-001__OE-SF-008_refund_chargeback.md`
- `use-cases/UC-ENT-001__OE-SF-009_recall.md`
- `use-cases/UC-ENT-001__OE-SF-010_support_adjustment.md`

Các subflow tiếp tục dùng canonical `UC-ENT-001` trong bản draft. Việc tạo hoặc nâng `UC-ENT-002+` thành canonical Use Case cần Programme Governance/Owner approval riêng.

## 24. Subscription requirements summary

- Subscription là EntitlementSource có thời hạn, không phải OwnershipRight.
- Activation/renewal chỉ từ verified payment/reconciliation source; client redirect không cấp quyền.
- State PAST_DUE, GRACE_PERIOD, CANCEL_AT_PERIOD_END, EXPIRED và TERMINATED phải giữ owned core độc lập. Baseline không có subscription state `REFUNDED`; verified mandatory correction dùng `TERMINATED` cùng append-only `MandatoryRemedyAdjustment` và exact approved effect.
- Provider-aware grace tối đa 7 ngày; không cấp offline license mới trong grace; downgrade giữ owned core/data và yêu cầu Owner chọn resource subscription vượt giới hạn.
- Một subscription source hết hạn phải trigger resolver đánh giá các source còn lại trước khi trả unavailable.

## 25. Gift requirements summary

- Gift chưa claim giữ trạng thái riêng và không cấp access cho purchaser hoặc recipient ngoài quyền đã có từ source khác.
- Recipient phải là adult PersonAccount; ChildProfile không claim gift.
- Purchaser không được xem Household, membership, ChildProfile, device hoặc entitlement khác của recipient.
- Invitation hết hạn 30 ngày và có thể reissue; purchaser được revoke/reassign trước claim; physical credential tách riêng, one-time/revocable/replaceable và không routine-expire khi pack còn supported.
- Gift claim phải atomic, idempotent, privacy-preserving và tạo ownership/provenance đúng recipient.

## 26. Transfer requirements summary

- Transfer là workflow riêng, không phải đổi HouseholdAccessGrant.
- Requester/recipient phải recent-auth và recipient phải chấp nhận bằng intent được bind.
- Verified mandatory-remedy adjustment, chargeback review, dispute hoặc recall pending phải chặn transfer theo approved policy; order-problem report đơn thuần không chặn transfer.
- Completion phải revoke/replace grant và OfflineLicense cũ theo policy, append ledger/audit và không tạo hai active owner.
- Completion không được mang theo hoặc liên kết ChildProfile, lịch sử chơi/học, tiến độ hay hoạt động Household của owner cũ sang recipient.
- Transfer dùng acceptance hai phía, cooling-off 48 giờ và 1 self-service transfer/OwnershipRight/rolling 90 ngày; thêm lần cần support dual review.

## 27. Offline License requirements summary

- OfflineLicense là signed delivery authorization gắn source, device, member/Household/ChildProfile scope, expiry và revocation version.
- License không phải ownership và không được phát hành từ stale membership/grant/device version.
- Device/member/grant revoke và recall làm license không còn đủ điều kiện refresh. TTL: owned-owner 30 ngày, Household grant 14 ngày, subscription 7 ngày, temporary tối đa 72 giờ; tối đa 5 active licensed devices/source.
- Clock skew/tamper signal không tự revoke ownership; xử lý phải fail safe và có recovery khi online.

## 28. Mandatory remedy/correction and chargeback requirements summary

- Consumer v1 không có voluntary/change-of-mind refund hoặc self-service refund request.
- Chỉ verified Commerce/Legal/reconciliation source được tạo MandatoryRemedyAdjustment; customer có thể báo vấn đề đơn hàng nhưng không tự tạo financial/right effect.
- Duplicate/incorrect charge, non-fulfillment, seller fault, non-conformity, recall hoặc nghĩa vụ pháp luật dùng correction/mandatory-remedy workflow; replacement/correction được ưu tiên khi lawful và safe.
- Không delete OwnershipRight/ledger/audit; adjustment tạo entry mới và transition theo approved exact effect.
- Chargeback/fraud action phải có appeal/review path; Agent và client redirect không được suspend/revoke quyền.

## 29. Recall requirements summary

- Recall source phải do `MOD-SAFETY` author và independent approver ký, xác định đúng product/edition/batch/pack/content, severity và effective time.
- Recall chặn exact safety scope; replacement được ưu tiên, safe digital subset chỉ giữ khi Safety approve, mandatory remedy áp dụng khi replacement không phù hợp/không có.
- Recall phải invalidate affected effective entitlement/cache/license bằng versioned signal mà không xóa provenance.
- Customer communication không lộ incident nội bộ; chỉ mô tả replacement, retained safe subset hoặc mandatory remedy đã được Safety/Legal phê duyệt.

## 30. Support Adjustment requirements summary

- Support operator xem projection đã che và tạo proposal/case, không direct grant/revoke/transfer/mandatory-remedy apply.
- Ownership/claim/transfer/chargeback/recall/mandatory-compensation adjustment enforce separation of duties; cùng actor không vừa propose vừa approve.
- Break-glass có exact scope, expiry, alert và audit; không được grant ownership, disable RLS/signature hoặc bypass child/privacy constraints.
- Adjustment phải có reason category, evidence reference, before/after allowlist và immutable audit; không lưu activation secret.

## 31. Phase 2 BA matrices

- `API_Gap_Matrix.csv` ánh xạ current contract sang versioned candidate `contracts/openapi/ownership-entitlement-1.2.yaml`.
- `Event_Matrix.csv` ánh xạ producer, trigger, minimal payload, privacy, ordering/idempotency và candidate schemas dưới `contracts/schemas/events/ownership-entitlement/1.2/`.
- `Data_Impact_Matrix.csv` là logical impact, không phải database schema.
- `Permission_Matrix_Delta.csv` chỉ đề xuất delta/negative requirements; không sửa canonical Permission Matrix.
- `Contract_Compatibility_Analysis.md`, `Effective_Entitlement_Merge_Matrix.csv` và `Security_Privacy_Control_Matrix.csv` là artefact remediation BA; không phải production contract hay Owner Decision mới.

## 32. Definition of Ready and Done for Phase 2

### Ready for review

- Bảy subflow có đủ 42 mục và liên kết rule/state/error/decision.
- Phase 1 invariants không bị thay đổi hoặc gộp.
- Mọi numeric limit và transfer/mandatory-remedy/recall/support behavior có approved hoặc signed-provisional decision source.
- API/event/data/permission outputs có versioned candidate và compatibility analysis; production publication là release task riêng.

### Done for documentation phase

- Phase 2 catalogues parse được; state/error/recovery/decision references đầy đủ.
- Gherkin bao phủ toàn bộ subflow và prototype/PNG bao phủ P0 visual states theo direct owner directive.
- Human visual approval vẫn `PENDING` và không được Codex tự tạo; production migration/RLS/runtime implementation cần task riêng.
- Closure review được chạy lại trên requirement/contract readiness baseline.
