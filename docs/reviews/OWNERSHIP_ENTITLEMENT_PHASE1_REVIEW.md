# Ownership & Entitlement — Phase 1 BA Self-Review

## Review metadata

- Review type: `BA_SELF_REVIEW`
- Review date: `2026-07-19`
- Reviewer: `Codex — BA self-review only; not an approval authority`
- Review status: `COMPLETE_NOT_APPROVED`
- Disposition: `BLOCKED_FOR_BASELINE_APPROVAL_AND_PRODUCTION_IMPLEMENTATION`
- Scope: OwnershipRight, HouseholdAccessGrant, Effective Entitlement, Pack Activation, Phase 1 Business Rules, State Machines, Error Catalogue, Owner Decision Gaps và traceability nền.
- Change policy: Báo cáo chỉ ghi nhận phát hiện. Không sửa FRS, Use Case, catalogue, contract, OpenAPI, migration, RLS hoặc production code.
- Candidate baseline được ghi trong FRS: `OWNERSHIP-ENTITLEMENT-PHASE2-0.2`.
- Candidate baseline được ghi trong ba Use Case Phase 1: `OWNERSHIP-ENTITLEMENT-PHASE1-0.1`.
- Approval: `NOT GRANTED`; báo cáo này không tự approve baseline, Owner Decision hoặc visual evidence.

### Post-review decision update — 2026-07-20

Sau self-review, Product Owner đã phê duyệt `OD-014`, `OE-ODG-003` và `OE-ODG-009` theo gói F-025. Mọi câu ở phần dưới nói ba decision này còn mở là **historical evidence đã được supersede**. Decision record hiện hành là `docs/decisions/OWNERSHIP_ENTITLEMENT_F025_DECISION_RECORD.md`; các blocker khác và trạng thái `NOT_APPROVED` của self-review không thay đổi.

## Severity

- `BLOCKER`: Vi phạm hoặc chưa khóa được boundary về ownership, security principal, claim authority/atomicity; không được dùng làm production baseline trước khi xử lý.
- `MAJOR`: Thiếu hoặc mâu thuẫn có thể tạo hành vi sai, recovery không thực hiện được hoặc trace không đủ để kiểm thử.
- `MINOR`: Chưa nhất quán hoặc chưa đủ rõ nhưng không tự nó cấp sai quyền.
- `OBSERVATION`: Kiểm soát đã có, điểm đạt hoặc công việc được hoãn đúng phase.

## Executive conclusion

Phase 1 **nhận diện đúng mô hình nghiệp vụ trong FRS, Use Case và Business Rules**:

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

Tuy nhiên, production contract/data/event hiện hành vẫn dùng mô hình `entitlement` tổng quát, activation contract vẫn nhận `account_id` từ caller, và PackActivationCredential chưa có state machine/authoritative claim-state owner. Vì vậy Phase 1 chưa đủ điều kiện được approve làm production baseline.

Tổng hợp phát hiện:

| Severity | Số lượng |
|---|---:|
| BLOCKER | 3 |
| MAJOR | 7 |
| MINOR | 4 |
| OBSERVATION | 8 |

## Kết quả theo 14 tiêu chí

| # | Tiêu chí | Kết quả |
|---:|---|---|
| 1 | Ownership và access có bị gộp không | `PASS` trong FRS/Use Case/BR; `BLOCKER` trong contract/data/event hiện hành vì `commerce.entitlement` và `entitlement.schema.json` vẫn chứa cả owned và shared access. |
| 2 | Household có bị biến thành owner không | `PASS` trong Phase 1 draft. Household chỉ là target của HouseholdAccessGrant. Canonical legacy vocabulary vẫn có nguy cơ gây nhầm và `OD-014/ODG-003` còn mở. |
| 3 | ChildProfile có bị dùng làm security principal không | `PASS` trong requirement. `BLOCKER` ở activation contract vì caller tự gửi một UUID `account_id`; contract không chứng minh server đã bind đúng adult PersonAccount. |
| 4 | Public Card ID có bị dùng để cấp quyền không | `PASS` trong rules và error mapping. Current OpenAPI chỉ nhận chuỗi `activation_code` chung, chưa có contract-level distinction hoặc purpose binding để loại Public Card ID. |
| 5 | Claim có atomic/idempotent/concurrency handling không | `PASS` ở prose và BR-ACT-009..014. `BLOCKER` ở state/contract mapping vì thiếu state machine cho credential và claim-state owner còn mở. |
| 6 | Subscription expiry có giữ owned core không | `PASS`; BR-OWN-009 và BR-ENT-003 giữ owned digital core độc lập với subscription. |
| 7 | Error nào chưa có recovery | Có recovery chưa thực hiện được cho timeout/dispute; một số denial/not-found không nêu bước tiếp theo; xem `OE-P1-M02` và `OE-P1-N04`. |
| 8 | State nào không thể đến hoặc không thể thoát | OwnershipRight `PENDING`, HouseholdAccessGrant `SUSPENDED`, grant change/move và toàn bộ lifecycle credential chưa kín; xem `OE-P1-B03` và `OE-P1-M01`. |
| 9 | Business Rule nào chỉ nằm trong prose | Có các security invariant chưa có Phase 1 rule ID/trace edge; xem `OE-P1-M06`. |
| 10 | Owner Decision nào bị tự chốt | Không có decision row nào bị đổi sang `APPROVED`; nhưng `R-COADMIN` đã xuất hiện trong `authorized_actor` khi `OE-ODG-008` còn mở; xem `OE-P1-M05`. |
| 11 | Quyền support/operator có quá rộng không | Module draft giới hạn đúng, nhưng Permission Matrix canonical vẫn quá thô và delta chưa authoritative; xem `OE-P1-M04`. |
| 12 | Audit có bị thiếu không | Mutation audit/ledger/outbox được quy định tốt. Audit cho resolver reads/cross-scope denial và credential lifecycle chưa xác định đầy đủ; xem `OE-P1-B03` và `OE-P1-N02`. |
| 13 | Privacy có bị lộ trong claim dispute không | Không thấy direct disclosure trong user copy/BR. Proof visibility, retention và dispute contract vẫn chưa khóa; xem `OE-P1-M07`. |
| 14 | Traceability có đầy đủ không | Chưa đầy đủ; có mismatch nội bộ và chuỗi Gherkin/test/task vẫn được hoãn Phase 6; xem `OE-P1-M03` và `OE-P1-O08`. |

## BLOCKER findings

### OE-P1-B01 — Contract/data/event hiện hành vẫn gộp ownership với access

**Checks:** 1, 2, 14.

**Evidence:**

- `Ownership_Entitlement_FRS.md` §3 và BR-OWN-001..004 tách đúng OwnershipRight, HouseholdAccessGrant, HouseholdMembership và Household.
- `data/Data_Dictionary.md` vẫn mô tả `commerce.entitlement` là `Access/ownership`.
- `contracts/schemas/entitlement.schema.json` dùng một entity có `account_id`, các loại vừa owned vừa `CAREGIVER_SHARED_ACCESS`, nhưng không có `ownership_right_id`, `household_access_grant_id`, target Household hoặc effective scope.
- `GET /v1/entitlements` trả schema tổng quát này.
- Event canonical `PackActivated` chỉ mang `pack_id`, `account_id`, `entitlement_id`; chưa tách OwnershipRight và HouseholdAccessGrant.
- `API_Gap_Matrix.csv`, `Event_Matrix.csv`, `Data_Impact_Matrix.csv` và trace row `TR-OE-P1-001..004` đã ghi nhận gap, nhưng contract authoritative chưa thay đổi.

**Impact:** Consumer hoặc implementation có thể coi shared access là ownership, coi account/Household projection là owner, hoặc mất provenance khi merge nhiều nguồn.

**Required before approval:** Product Owner phải resolve `OD-014/ODG-003`; sau đó contract/data/event cần versioning và compatibility analysis riêng. Báo cáo này không thực hiện các thay đổi đó.

### OE-P1-B02 — Activation contract chưa bind claimant vào authenticated adult PersonAccount

**Checks:** 3, 4, 5.

**Evidence:**

- `POST /v1/packs/activate` trong `contracts/openapi/platform-api-1.1.yaml` yêu cầu caller gửi `account_id`.
- Cùng request chỉ định nghĩa `activation_code` là string dài từ 8 đến 128 ký tự; không có purpose-bound private credential type hoặc contract guard phân biệt Public Card ID.
- `OE-SF-002` §18, §19 và §30 yêu cầu server-derived claimant context, adult PersonAccount, từ chối client account override và ghi rõ current API là gap.
- BR-OWN-005, BR-ACT-006..007 và BR-GRANT-008 cấm ChildProfile/device/public identifier trở thành principal hoặc proof.

**Impact:** Nếu implementation dựa trực tiếp trên contract hiện hành, caller có thể đề xuất UUID không phải authenticated adult account; contract cũng chấp nhận hình thức input quá rộng so với secret tối thiểu 128-bit và Public Card ID separation.

**Required before approval:** Activation command phải bind claimant từ auth context và dùng versioned private-credential contract. Đây là OpenAPI/security implementation blocker, không được sửa trong task review này.

### OE-P1-B03 — Thiếu PackActivationCredential state machine và authoritative claim-state owner

**Checks:** 5, 8, 12.

**Evidence:**

- FRS §6 công bố lifecycle logic của PackActivationCredential; `OE-SF-002` yêu cầu consumed/revoked/expired handling.
- `State_Transitions.csv` không có state machine `PACK_ACTIVATION_CREDENTIAL`.
- Atomic claim cần cùng thay đổi credential, PackInstance, OwnershipRight, optional grant, ledger, audit, outbox và idempotency result.
- `OE-ODG-011` vẫn mở về module sở hữu PackInstance claim state; `Data_Impact_Matrix.csv` cũng ghi owner của PackActivationCredential chưa xác định giữa `MOD-PHYSICAL` và `MOD-ENT`.

**Impact:** Không thể chứng minh một credential chỉ có một terminal success, revoke/expire không race với claim, hoặc mọi audit evidence nằm trong một authoritative transaction boundary.

**Required before approval:** Resolve `OE-ODG-011`; xác định aggregate/transaction owner; thêm state/transition contract có actor, guard, audit, idempotency, concurrency và invalid-transition behavior. Không tự chọn owner trong báo cáo này.

## MAJOR findings

### OE-P1-M01 — State machines Phase 1 chưa kín

**Checks:** 8.

Các state/command chưa có đường đi đầy đủ:

- `OWNERSHIP_RIGHT: NONE -> PENDING -> ACTIVE`; `PENDING` không có fail/cancel/expire/reject path trong Phase 1. Nếu reservation `PENDING` đã commit nhưng source không hoàn tất, state có thể bị kẹt.
- `HOUSEHOLD_ACCESS_GRANT: ACTIVE -> SUSPENDED`; Phase 1 chỉ cho revoke/expire, trong khi trigger mô tả temporary source/risk suspension. Reinstatement chỉ là Phase 2 reference.
- `OE-SF-003` và BR-GRANT-002/004 cho phép `change/move`, nhưng không có transition update/move với expected-version, audit và invalid-state behavior.
- `OWNERSHIP_SUSPENDED` và `ENTITLEMENT_EXPIRED` được nêu trong Phase 1 Use Case error mapping nhưng state tạo ra chúng chỉ là Phase 2 reference hoặc chưa thuộc Phase 1 graph.

**Required follow-up:** Product/Domain Owner phải xác định terminal/recovery semantics; không được tự suy ra transition.

### OE-P1-M02 — Một số recovery được mô tả nhưng chưa thể thực hiện

**Checks:** 7.

- `PACK_CLAIM_TIMEOUT` yêu cầu status lookup, nhưng `API-OE-004` đang `MISSING`.
- `ACTIVATION_SECRET_ALREADY_CLAIMED`, `CLAIM_DISPUTE_REQUIRED` và `OWNERSHIP_SOURCE_CONFLICT` phụ thuộc privacy-safe dispute flow, nhưng `API-OE-005` đang `MISSING_BLOCKED_OWNER_DECISION`.
- `PACK_NOT_ELIGIBLE` có `support_case_required=MAYBE`, chưa đáp ứng yêu cầu FRS rằng support-case mapping phải rõ.
- `OWNERSHIP_NOT_FOUND`, `ENTITLEMENT_NOT_FOUND`, `HOUSEHOLD_ACCESS_DENIED` và `FAMILY_CHILD_SCOPE_INVALID` chưa xác định recovery command hoặc condition chuyển từ terminal denial sang retryable state.

**Impact:** Client có thể tạo idempotency intent mới sau timeout, gửi secret vào kênh support, hoặc để người dùng ở trạng thái không có lối tiếp tục.

### OE-P1-M03 — Traceability foundation có mismatch nội bộ

**Checks:** 14.

Các mismatch xác định được:

- `TR-OE-P1-001` thiếu `RECENT_AUTH_REQUIRED` và `SERVICE_PERMISSION_DENIED` so với error mapping của `OE-SF-001`.
- `TR-OE-P1-003` thiếu `OWNERSHIP_SUSPENDED` và `ENTITLEMENT_EXPIRED` so với `OE-SF-003`.
- `OWNERSHIP_STATE_CONFLICT` và `PACK_STATE_CONFLICT` được State Transitions sử dụng nhưng không được nối đầy đủ tới Use Case/trace row tương ứng.
- `TR-OE-P1-001` không mang đủ BR-ENT-001, BR-ENT-006, BR-SEC-003 đã được Use Case tham chiếu.
- `TR-OE-P1-002` không mang BR-PHY-005, BR-SEC-003, BR-OBS-002.
- `TR-OE-P1-003` không mang BR-ENT-003 và BR-SEC-003.
- Trace của activation không có `PACK_ACTIVATION_CREDENTIAL` vì state machine này chưa tồn tại.

**Impact:** Automated coverage report có thể báo đủ dù requirement, rule, state và error chưa cùng một chuỗi.

### OE-P1-M04 — Permission canonical của Support còn quá thô

**Checks:** 11.

**Evidence:**

- `operations/Permission_Matrix.csv` cho `R-SUPPORT`: `manage_entitlement_support=ALLOW`, `transfer_pack_ownership=LIMITED`, `request_refund=LIMITED`.
- Phase 1 FRS và BR-GRANT-014 cấm direct ownership/access mutation.
- `Permission_Matrix_Delta.csv` giới hạn Support vào masked case-scoped read/proposal, nhưng các row là `BA_DELTA_ONLY` hoặc `BLOCKED_OWNER_DECISION` và mang phase `PHASE_2`.

**Impact:** Từ `ALLOW/LIMITED` không suy ra được command, resource guard, separation of duties hoặc trường dữ liệu được xem; implementation dựa vào canonical matrix có thể cấp rộng hơn Phase 1.

**Required follow-up:** Trước implementation, permission canonical phải có command-level guard; trong thời gian chưa quyết định, direct grant/revoke/transfer/ownership override phải fail closed.

### OE-P1-M05 — Open Co-admin authority bị mã hóa trong `authorized_actor`

**Checks:** 10, 11.

`OE-ODG-008` vẫn `OPEN_OWNER_DECISION_REQUIRED` và Permission Delta yêu cầu Co-admin `DENY` cho tới khi có quyết định. Tuy nhiên các transition `request_grant` và `revoke_grant` đã liệt kê `R-COADMIN` trong `authorized_actor`.

Status row là `DRAFT_WITH_OWNER_DECISION`, nên chưa phải auto-approval chính thức; dù vậy, consumer chỉ đọc cột actor có thể hiểu Co-admin đã được authorize.

**Required follow-up:** Giữ Co-admin ngoài effective actor set hoặc biểu diễn actor candidate theo cách fail-closed cho tới khi `OE-ODG-008` được quyết định. Báo cáo không tự chọn phương án.

### OE-P1-M06 — Security rules quan trọng chỉ nằm trong prose hoặc chưa có Phase 1 trace edge

**Checks:** 3, 4, 9, 12.

Các yêu cầu sau chưa có một Phase 1 Business Rule ID độc lập và trace đầy đủ:

- Claimant PersonAccount phải server-derived; client-supplied account/Household ID không được override auth context.
- Authenticate/authorize actor và resource scope trước khi xác nhận resource tồn tại.
- Support không impersonate claimant; break-glass không grant ownership.
- Failed/replayed recent-auth step-up không consume activation credential.
- Error timing/message phải giảm claimant/resource enumeration.

Một phần được bao phủ gián tiếp bởi BR-ENT-009/014, BR-GRANT-014, global BR-SEC/BR-OBS hoặc Phase 2 BR-SUPPORT, nhưng Phase 1 chưa có trace edge đủ cụ thể để kiểm thử các invariant trên.

### OE-P1-M07 — Claim-dispute privacy đúng hướng nhưng data boundary chưa khóa

**Checks:** 7, 12, 13.

BR-ACT-013, error messages và `OE-SF-002` cấm tiết lộ claimant identity, Household, contact, device, order và exact claim time. Không phát hiện user-facing copy nào tiết lộ trực tiếp các dữ liệu này.

Tuy nhiên:

- `OE-ODG-007` về proof, reviewer và retention còn mở.
- Claim-dispute API đang thiếu; event candidate chưa có schema.
- Chưa có field-level view tách requester, Support và Security cho proof/claim evidence.
- Chưa có lifecycle cho dispute intake reference hoặc deterministic audit/retention behavior của evidence.

**Impact:** Privacy không bị lộ trong prose hiện tại, nhưng chưa đủ contract để chứng minh dữ liệu sẽ không lộ trong dispute implementation.

## MINOR findings

### OE-P1-N01 — Candidate baseline metadata không đồng nhất

FRS ghi `OWNERSHIP-ENTITLEMENT-PHASE2-0.2` và phase `PHASE_1_AND_PHASE_2_DOCUMENTATION`; ba Use Case Phase 1 ghi `OWNERSHIP-ENTITLEMENT-PHASE1-0.1`. Chưa có metadata giải thích Phase1-0.1 là embedded snapshot hay superseded component của Phase2-0.2.

**Impact:** Reviewer và trace consumer không thể chọn một baseline identifier duy nhất cho Phase 1 review.

### OE-P1-N02 — Audit cho resolver reads/cross-scope denial chưa deterministic

Mutation ownership/grant/claim đều có audit/ledger/outbox atomic và mọi Phase 1 transition có `audit_required=YES`. Tuy nhiên `OE-SF-003` chỉ nói resolver reads “may use” telemetry và sensitive denials được audit “according to security policy”, chưa nêu chính xác denial/read nào bắt buộc audit, retention class và correlation requirements.

### OE-P1-N03 — Phase label của gap matrices làm mất dependency khi lọc Phase 1

Các row `API-OE-001..009`, event/data/permission liên quan trực tiếp `OE-SF-001..003` đều mang phase `PHASE_2`, dù Phase 1 trace đang phụ thuộc các gap này. Công cụ lọc `phase=PHASE_1` sẽ không tìm thấy dependency rows.

### OE-P1-N04 — Một số error copy chưa đáp ứng đủ recovery copy contract

`OWNERSHIP_NOT_FOUND`, `ENTITLEMENT_NOT_FOUND` và `SERVICE_PERMISSION_DENIED` không nói rõ bước tiếp theo; một số message cũng không xác nhận “không có quyền/dữ liệu nào bị thay đổi”. Đây là gap tài liệu; user-facing visual/copy review vẫn thuộc visual batch sau.

## OBSERVATIONS

### OE-P1-O01 — OwnershipRight và HouseholdAccessGrant được tách đúng

FRS, BR-OWN-001..004, BR-GRANT-001..002 và ba Use Case không dùng grant để thay owner. Membership change không tạo, chuyển hoặc xóa ownership.

### OE-P1-O02 — Household không được coi là ownership principal trong consumer draft

Household là access target. `OD-014/ODG-003` vẫn mở cho formal supersession/B2B-school exception; draft không tự áp dụng ngoại lệ.

### OE-P1-O03 — ChildProfile không phải Auth User

BR-OWN-005, BR-GRANT-007 và authorization sections đều coi ChildProfile là dependent scope, không phải claimant, owner hoặc security principal.

### OE-P1-O04 — Public Card ID không cấp quyền

BR-OWN-006, BR-ACT-007, BR-ENT-001 và error `PUBLIC_CARD_ID_NOT_ACTIVATION_SECRET` đều tách public identifier khỏi private one-time activation secret.

### OE-P1-O05 — Claim semantics trong requirement có atomicity/idempotency/concurrency tốt

BR-ACT-009..014 và `OE-SF-002` mô tả one winner, same-intent replay, different-intent conflict, timeout-after-commit, same-account replay, cross-account generic conflict và full rollback khi audit/outbox thất bại.

### OE-P1-O06 — Subscription expiry giữ owned digital core

BR-OWN-009 và BR-ENT-003 là inherited canonical rules. Resolver cũng phải đánh giá source còn lại trước khi trả unavailable.

### OE-P1-O07 — Owner Decisions chưa bị tự đổi trạng thái

Tất cả row trong module `Owner_Decision_Gaps.csv` vẫn là `OPEN_OWNER_DECISION_REQUIRED`. Không có row `APPROVED`, `RESOLVED` hoặc owner/human approval giả.

Các decision ảnh hưởng trực tiếp Phase 1 gồm ít nhất: `OD-014`, `OD-016`, `OD-042`, `ODG-003`, `OE-ODG-001..011`; `OE-ODG-012..013` là dependency resolver/device/offline tiếp theo.

### OE-P1-O08 — Traceability cuối và acceptance được hoãn đúng phase nhưng chưa hoàn tất

Phase 1 đã có `TR-OE-P1-001..006` làm foundation. Gherkin, acceptance test, implementation task, independent review và final traceability vẫn là `PLANNED_PHASE_6`/`NOT_AUTHORIZED`; vì vậy không được diễn giải foundation hiện tại là end-to-end coverage hoàn chỉnh.

## Required gates before any approval

1. Product Owner resolve hoặc xác nhận blocker decisions, đặc biệt `OD-014/ODG-003`, `OE-ODG-001`, `OE-ODG-003..004`, `OE-ODG-007..011`.
2. Contract owner lập versioned remediation cho generic entitlement model và caller-supplied activation `account_id`; không reuse contract hiện hành như production authorization source.
3. Domain owner khóa claim aggregate/state ownership và credential state machine.
4. BA cập nhật state/recovery/Business Rule/traceability theo decision đã duyệt.
5. Security/Privacy review command binding, non-enumeration, dispute evidence và Support permission.
6. Phase 6 bổ sung Gherkin, negative-security acceptance và independent review.

## Verification performed

- Tất cả CSV trong module parse được bằng UTF-8.
- Các artefact Phase 1 đọc được bằng strict UTF-8; không phát hiện replacement character hoặc mojibake sequence trong phạm vi kiểm tra.
- Không phát hiện duplicate Phase 1 Business Rule ID.
- Mọi error code được ba Use Case Phase 1 tham chiếu đều tồn tại trong module Error Catalogue, dù một số row là `PHASE_2_REFERENCE`.
- Mọi Phase 1 state-transition row có actor, guard, side effects, event, audit, idempotency và invalid-transition behavior; vấn đề là coverage/lifecycle còn thiếu như các finding ở trên.

## Review statement

Đây là báo cáo self-review, không phải approval. Không Owner Decision, requirement baseline, contract, visual baseline hoặc implementation nào được đánh dấu `APPROVED` bởi báo cáo này.
