# Ownership & Entitlement — Independent BA, Security & Entitlement Review

## 1. Review metadata

- Review type: `INDEPENDENT_BA_SECURITY_ENTITLEMENT_REVIEW`
- Review date: `2026-07-20`
- Reviewer: `Codex acting as independent reviewer; not an approval authority`
- Scope: Chỉ module Ownership & Entitlement, gồm hành trình mua–sở hữu–chia sẻ–kích hoạt–dùng–hết hạn; các dependency contract cần thiết của Identity & Household, Commerce, Physical Pack, Audit, Support và Safety chỉ được đọc để kiểm tra boundary.
- Change policy: Chỉ ghi nhận phát hiện. Không sửa FRS, Use Case, Business Rule, Owner Decision, contract, state machine, prototype, screen requirement, test hoặc production code.
- Approval: `NOT GRANTED`
- Overall disposition: `BLOCKED_FOR_REQUIREMENT_BASELINE_APPROVAL_AND_PRODUCTION_IMPLEMENTATION`
- Visual disposition: `PENDING_HUMAN_VISUAL_APPROVAL`; báo cáo này không approve visual hoặc baseline.

> **Historical snapshot:** Các finding/count bên dưới là evidence tại ngày 2026-07-20. Remediation và independent re-review ngày 2026-07-21 được ghi tại `docs/reviews/OWNERSHIP_ENTITLEMENT_CLOSURE_REVIEW_2026-07-21.md`, với kết quả hiện tại `BLOCKER unresolved = 0`, `MAJOR unresolved = 0`. Không dùng count lịch sử này làm trạng thái hiện hành.

### Post-review decision update — 2026-07-20

Sau thời điểm chụp evidence của review này, Product Owner đã phê duyệt gói `F-025`: `OD-014 = PersonAccount consumer`, `OE-ODG-003 = tối đa một HouseholdAccessGrant active và không silent auto-grant`, `OE-ODG-009 = source-specific merge matrix với scoped safety deny`. Vì vậy các câu mô tả ba decision này là `OPEN` ở phần dưới là **historical evidence đã được supersede**, không phải trạng thái hiện tại.

Quyết định mới được ghi tại `docs/decisions/OWNERSHIP_ENTITLEMENT_F025_DECISION_RECORD.md`; F-025 hiện có 36 PNG review candidates. Báo cáo độc lập chưa được chạy lại, các blocker contract/API/event/data, Owner Decision khác và `PENDING_HUMAN_VISUAL_APPROVAL` vẫn giữ nguyên.

## 2. Severity

- `BLOCKER`: Boundary ownership/security/entitlement chưa deterministic hoặc có thể cấp, giữ, thu hồi hay trình bày quyền sai; không được dùng làm production baseline trước khi xử lý.
- `MAJOR`: Thiếu contract, recovery, state, privacy, permission hoặc evidence có thể tạo hành vi sai hoặc làm acceptance không kiểm thử được.
- `MINOR`: Mismatch metadata, vocabulary hoặc chi tiết chưa nhất quán nhưng không tự nó cấp sai quyền.
- `OBSERVATION`: Kiểm soát đúng hướng, điểm đạt hoặc giới hạn review được ghi nhận; không phải approval.

## 3. Sources reviewed

Nguồn chính đã kiểm tra:

- `docs/requirements/02_ownership_entitlement/Ownership_Entitlement_FRS.md` và mười subflow `OE-SF-001..010`;
- toàn bộ `Business_Rules.csv`, `State_Transitions.csv`, `Error_Catalogue.csv`, `API_Gap_Matrix.csv`, `Event_Matrix.csv`, `Data_Impact_Matrix.csv`, `Permission_Matrix_Delta.csv`, `Owner_Decision_Gaps.csv`;
- `docs/traceability/Ownership_Entitlement_Traceability.csv`, các row ENT-001 trong `docs/traceability/Screen_Visual_Traceability.csv`, Initial Traceability, Test Catalogue và Requirements Traceability;
- OpenAPI 1.1, `entitlement.schema.json`, `PackActivated.payload.schema.json`, Event Catalogue và permission/actor catalogues hiện hành;
- Identity & Household baseline 1.1, ADR-001, Security Dependency Contract, command-permission matrix và entitlement architecture dependency;
- tám Screen Requirement `F-018`, `F-019`, `F-020`, `F-021`, `F-022`, `F-023`, `F-025`, `F-045`; Screen Catalogue canonical; tám manifest; Flutter prototype; 128 PNG review candidates; visual/accessibility self-review và gallery;
- design standard, screen deliverable contract, screen template, tokens, brand rules và screen-review checklist.

## 4. Executive conclusion

Requirement draft tách đúng `PersonAccount`, `OwnershipRight`, `HouseholdAccessGrant`, `HouseholdMembership` và Effective Entitlement; mô tả activation atomic/idempotent/concurrency-safe tốt; bảo toàn owned digital core khi subscription hết hạn; không phát hiện raw activation secret hoặc claimant identity trong 128 PNG đã render; không phát hiện dark pattern trong các candidate đã xem.

Tuy nhiên module **chưa đủ điều kiện baseline hoặc implementation**. Các blocker chính là:

1. Effective Entitlement chưa có precedence/merge matrix được duyệt, nên cùng một snapshot nguồn vẫn chưa bảo đảm một kết quả deterministic.
2. Contract hiện hành vẫn gộp ownership với shared/time-bound access và activation vẫn nhận `account_id` do caller gửi.
3. `R-OWNER` là role của Household nhưng đang được dùng như ownership holder của PersonAccount; sau khi mất role/membership, purchaser vẫn sở hữu nhưng permission draft không còn actor ổn định để đọc/quản lý quyền của chính mình.
4. PackActivationCredential chưa có state machine và authoritative claim-state owner; activation status/dispute recovery contract còn thiếu.
5. Refund/chargeback/recall/transfer/offline propagation và compensation vẫn bị chặn bởi Owner Decision, nên journey end-to-end chưa đóng.
6. Không có Gherkin `.feature` cho module; acceptance/security/concurrency coverage và chuỗi trace đến implementation task chưa tồn tại.
7. UI `F-020/OFFLINE` có thể tuyên bố sai rằng command chưa được gửi và quyền chưa đổi khi mất mạng xảy ra sau khi server đã nhận/commit.
8. Screen/prototype mới là partial review candidate; có canonical state chưa render, phase 2 screen chưa có deliverable, một số checklist tự đánh dấu đạt dù evidence bị block.

### Finding count

| Severity | Count |
|---|---:|
| BLOCKER | 8 |
| MAJOR | 9 |
| MINOR | 4 |
| OBSERVATION | 7 |

## 5. Result against the 22 requested checks

| # | Check | Result | Primary findings |
|---:|---|---|---|
| 1 | Toàn bộ journey mua–sở hữu–chia sẻ–kích hoạt–dùng–hết hạn | `BLOCKED` | B05, M01, M02 |
| 2 | Ownership khác Household access | `PARTIAL` | O01 đúng trong draft; B02/B03 còn conflict ở contract và principal |
| 3 | Entitlement resolution deterministic | `BLOCKED` | B01 |
| 4 | Precedence nhiều nguồn | `BLOCKED` | B01 |
| 5 | Pack activation atomic/idempotent/concurrency-safe | `PARTIAL/BLOCKED` | O02 đúng ở prose; B04 chưa có aggregate/state contract |
| 6 | Secret không log/lộ UI | `PARTIAL` | O03; M04 |
| 7 | Claim dispute bảo vệ riêng tư | `PARTIAL` | O03; M05 |
| 8 | Refund/chargeback/recall compensation | `BLOCKED` | B05 |
| 9 | Offline license expiry/revoke | `PARTIAL/BLOCKED` | O05; B01/B05; M01/M02 |
| 10 | Subscription expiry giữ owned core | `PASS_AT_REQUIREMENT_LEVEL` | O04; acceptance vẫn thiếu theo B06 |
| 11 | Transfer không lộ ChildProfile history | `BLOCKED` | M06 |
| 12 | Support/operator separation of duties | `PARTIAL/BLOCKED` | M07 |
| 13 | State transition dead-end/illegal path | `BLOCKED` | M01 |
| 14 | Error không có recovery | `BLOCKED` | M02, M08, N02 |
| 15 | API/event gap đầy đủ | `MAJOR_GAPS` | M02, M03 |
| 16 | Gherkin happy/alternative/negative/security | `BLOCKED` | B06 |
| 17 | Screen loading/error/offline/permission | `BLOCKED` | B07, B08, M08 |
| 18 | Visual prototype khớp requirement | `BLOCKED` | B08 |
| 19 | Dark pattern | `PASS_FOR_RENDERED_CANDIDATES_ONLY` | O06; blocked states chưa đánh giá được |
| 20 | Policy bị Codex tự chốt | `PARTIAL` | O07 không đổi status; M07 vẫn encode actor/policy đang mở |
| 21 | Traceability đầy đủ | `BLOCKED` | B06, M09, N04 |
| 22 | Mâu thuẫn Identity & Household | `BLOCKED` | B03 |

## 6. BLOCKER findings

### OE-IR-B01 — Effective Entitlement chưa deterministic vì precedence/merge matrix còn mở

**Checks:** 3, 4, 8, 9, 10.

**Evidence:**

- FRS §9 rule 6 yêu cầu một source hết hiệu lực không làm mất quyền từ source khác, nhưng rule 8 ghi source precedence khi quyền/restriction xung đột là `[OWNER DECISION REQUIRED]`.
- `OE-ODG-009` vẫn `OPEN_OWNER_DECISION_REQUIRED`; các lựa chọn “most permissive”, “most restrictive safety” và source-specific matrix tạo kết quả khác nhau cho cùng input.
- `BR-ENT-004` yêu cầu offline expiry không làm mất phiên chơi đang diễn ra, trong khi recall có thể cần fail closed ngay; `BR-RECALL-004`, `BR-OFFLINE-009` và subscription/grant rules không có merge table giải quyết xung đột này.
- `API-OE-008`, `EV-OE-006`, `Entitlement`/`EntitlementSource` logical model và các screen data-bearing `F-025/F-045` đều bị chặn bởi cùng decision.

**Impact:** Resolver có thể cho phép hoặc từ chối khác nhau giữa runtime, offline license, cache và UI; safety recall, shared access và owned core có thể ghi đè sai lẫn nhau.

**Gate before approval:** Product/Safety/Entitlement Owner phải phê duyệt một matrix deterministic theo source, restriction, scope, evaluation time và version. Báo cáo không chọn phương án.

### OE-IR-B02 — Contract hiện hành vẫn gộp ownership/access và không bind claimant từ auth context

**Checks:** 1, 2, 3, 5, 6, 15.

**Evidence:**

- `contracts/schemas/entitlement.schema.json` dùng một entity cho `OWNED_DIGITAL_CORE`, `SUBSCRIPTION_LIBRARY`, `SCHOOL_LICENSE` và `CAREGIVER_SHARED_ACCESS`; không có `ownership_right_id`, `household_access_grant_id`, target Household hoặc effective scope.
- `GET /v1/entitlements` trả entity tổng quát này; `PackActivated` chỉ có `pack_id`, `account_id`, `entitlement_id`.
- `POST /v1/packs/activate` yêu cầu caller gửi `account_id` và `activation_code`; claimant không được contract-level bind vào authenticated adult PersonAccount.
- `activation_code` là string chung dài 8–128, không có purpose-bound credential type hoặc contract guard phân biệt Public Card ID/private secret.
- Module matrices ghi nhận đây là `PARTIAL_GAP`, nhưng chưa có versioned replacement contract hoặc compatibility analysis.

**Impact:** Implementation dựa trên contract hiện hành có thể coi Household/shared/subscription access là ownership, hoặc cho caller đề xuất account/UUID không phải authenticated adult claimant.

**Gate before approval:** Contract owner phải có versioned OwnershipRight/AccessGrant/Effective Entitlement/activation contract và compatibility plan sau khi Owner Decision liên quan được giải quyết.

### OE-IR-B03 — Ownership principal/actor mâu thuẫn với Identity & Household và tạo lifecycle dead-end sau khi rời Household

**Checks:** 1, 2, 11, 12, 22.

**Evidence:**

- `operations/Actor_Catalogue.csv` định nghĩa `R-OWNER` là “Chủ duy nhất của Household”.
- Ownership Use Cases, FRS actor table và `Permission_Matrix_Delta.csv` dùng chính `R-OWNER` như holder/reader/manager của OwnershipRight thuộc PersonAccount.
- Requirement đồng thời quy định rời Household hoặc bị revoke membership không xóa OwnershipRight.
- Sau khi PersonAccount không còn role `R-OWNER`, draft không định nghĩa một ownership-holder principal độc lập để người mua đọc hoặc quản lý quyền vẫn thuộc mình.
- Identity command matrix dùng role Household và authorization version; Entitlement draft chưa có command-level mapping canonical sang ownership-holder independent of membership.
- OpenAPI step-up purpose có `OWNER_TRANSFER` cho Household transfer nhưng không có purpose rõ cho pack activation/OwnershipRight transfer, làm hai loại “owner transfer” dễ bị dùng nhầm.

**Impact:** Household role có thể vô tình cấp quyền trên tài sản PersonAccount, hoặc người mua mất khả năng truy cập/quản lý owned core sau membership/role change dù ownership vẫn phải tồn tại.

**Gate before approval:** Identity/Entitlement Owner phải chốt security principal và command mapping không phụ thuộc Household role để chứng minh ownership; không được dùng client role hoặc membership làm proof.

### OE-IR-B04 — Atomic activation mới là prose; credential lifecycle và transaction owner chưa có contract đóng

**Checks:** 5, 6, 13, 14, 15.

**Evidence:**

- `OE-SF-002`, `BR-ACT-009..014` mô tả đúng one-winner, idempotent replay, timeout-after-commit và rollback.
- `State_Transitions.csv` không có state machine `PACK_ACTIVATION_CREDENTIAL`, dù FRS nêu `ISSUED/ACTIVE/CLAIMED/REVOKED/EXPIRED` và flows cần consume/revoke/expire.
- `OE-ODG-011` chưa chốt module sở hữu claim state của PackInstance; Data Impact cũng ghi owner PackActivationCredential/claim projection chưa xác định.
- Không thể chứng minh một transaction authoritative bao trùm credential, PackInstance, OwnershipRight, optional grant, ledger, audit, outbox và idempotency result khi aggregate owner còn mở.
- `API-OE-004` activation outcome còn `MISSING`; timeout recovery không thực thi được.

**Impact:** Claim/revoke/expire race có thể tạo duplicate hoặc partial right; client không thể phân biệt timeout trước commit với timeout sau commit.

**Gate before approval:** Phải có authoritative aggregate/state contract, unique/CAS invariant, invalid-transition rules và safe status lookup; báo cáo không chọn module owner.

### OE-IR-B05 — Journey end-to-end và compensation chưa đóng bởi Owner Decisions

**Checks:** 1, 8, 9, 10, 13.

**Evidence:**

- Thời điểm tạo digital owned core vẫn mở tại `OE-ODG-001`; purchase/fulfillment và activation có thể tạo ownership ở các thời điểm khác nhau.
- Initial Household grant/quota vẫn mở tại `OE-ODG-003`.
- Gift expiry/revoke, transfer permission/proof/cooling-off/count, offline TTL/revoke propagation, refund effect, chargeback suspend/revoke/appeal, recall compensation/replacement và support approval matrix đều `OPEN_OWNER_DECISION_REQUIRED` (`OD-012`, `OD-015`, `OD-016`, `OD-042`, `OE-ODG-014..020`).
- FRS/Use Cases giữ các effects ở trạng thái blocked, đúng với policy “không tự chốt”, nhưng vì vậy chưa có một hành trình mua–sở hữu–chia sẻ–dùng–hết hạn–bồi hoàn hoàn chỉnh.

**Impact:** Không thể xác định terminal right, compensation, old-grant/license effect hoặc user promise cho refund/chargeback/recall/transfer.

**Gate before approval:** Các Owner/Legal/Commerce/Safety/Privacy decisions liên quan phải được quyết định và versioned artefact được cập nhật bởi owner có thẩm quyền. Báo cáo không thay đổi decision.

### OE-IR-B06 — Không có Gherkin module và traceability chưa tới acceptance/implementation

**Checks:** 5, 7, 8, 9, 10, 11, 12, 13, 14, 16, 21.

**Evidence:**

- Không tồn tại `tests/acceptance/02_ownership_entitlement/*.feature`; mười Use Case chỉ liệt kê scenario “Planned Phase 6”.
- Không có scenario executable cho happy, alternative, negative, concurrency, privacy, secret logging, compensation, revocation, SoD hoặc child-history transfer.
- `Ownership_Entitlement_Traceability.csv` ghi `gherkin_status=PLANNED_PHASE_6` và `implementation_status=NOT_AUTHORIZED` cho mọi subflow.
- 120 screen trace rows dùng `gherkin_file=[PLANNED PHASE 6]`; `codex_task=OWNERSHIP_ENTITLEMENT_VISUAL_BATCH_A` là nhãn, không phải task file kiểm chứng được.
- `TEST-ENT-001` chỉ là một catalogue row “Activation atomicity”; `tests/Requirements_Traceability.csv` ghi `BASELINED` nhưng không có test implementation.

**Impact:** Coverage report có thể trông đầy đủ ở mức catalogue nhưng không chứng minh bất kỳ invariant P0 nào; negative/security coverage bằng 0 ở executable acceptance layer.

**Gate before approval:** Phải có Gherkin và trace edge thực tới acceptance file/test/task cho tất cả subflow và security boundary; không được diễn giải `PLANNED`/catalogue row là evidence.

### OE-IR-B07 — `F-020` tuyên bố sai outcome khi command có thể đã commit

**Checks:** 5, 6, 14, 17, 18.

**Evidence:**

- State Matrix `F-020/OFFLINE` dùng trigger “Mất mạng trước hoặc trong kiểm tra”, nhưng content/PNG khẳng định “Nội dung trong ô nhập không được gửi đi” và “Không có quyền nào thay đổi”.
- `OE-SF-002` nêu timeout-after-commit là một alternative hợp lệ: retry/status lookup phải trả committed outcome.
- `F-020/LOADING` hiển thị secondary action “Hủy” nhưng không đặc tả hủy UI có hay không thể hủy server command; screen safe exit không có activation status handoff.
- `API-OE-004` status lookup đang thiếu.

**Impact:** Người dùng có thể được trấn an sai, thoát rồi gửi intent/key mới, hoặc không biết ownership đã commit. Đây là trust/security error ở transaction boundary, không chỉ là copy preference.

**Gate before visual/requirement approval:** Screen state phải phân biệt pre-submit, in-flight/unknown và committed outcome theo contract được duyệt; không được tuyên bố “chưa gửi/chưa đổi” khi chưa có evidence. Báo cáo không sửa copy.

### OE-IR-B08 — Screen/prototype evidence chưa đủ và có assertion đạt không đúng evidence

**Checks:** 16, 17, 18, 19, 21.

**Evidence:**

- Validator kỹ thuật xác nhận 8 manifest, 120 state rows, 32 rendered states và 128 PNG, nhưng 19 state `RENDER_BLOCKED` và human approval vẫn `PENDING`.
- Canonical Screen Catalogue định nghĩa `F-021` là claim confirmation (`READY/CLAIMING`), `F-022` là activation success, `F-025` là Pack Detail, `F-045` có ownership/share/transfer/revoke; prototype chỉ render recalled, already-self, loading/error/session subsets tương ứng.
- `F-025` không có PNG nào nhưng Accessibility Acceptance vẫn đánh `[x]` “Bốn viewport đã render cho mỗi state có evidence” và `[x]` LARGE_TEXT/REDUCED_MOTION; `F-045` có nhiều blocked states nhưng dùng cùng assertion tổng quát.
- `F-022` render `READ_ONLY` already-self nhưng LARGE_TEXT/REDUCED_MOTION bị block theo success composition; vì vậy already-self chưa có chính các accessibility variants của nó.
- Phase 2 Use Cases tham chiếu `F-026`, `F-042`, `F-046..F-049`, `O-028` hoặc future screen nhưng không có Screen Requirement/prototype/manifest/PNG trong module review.
- Mọi human reviewer vẫn `UNASSIGNED`; không có approved baseline.

**Impact:** Prototype chỉ khớp một phần requirement; checklist/count có thể bị hiểu nhầm là visual completeness. Accessibility/trust chưa đủ evidence và không thể approve.

**Gate before visual approval:** Semantic state coverage phải khớp canonical screen requirement, false-positive checklist phải được reviewer có thẩm quyền xử lý, phase-applicable screen deliverables phải tồn tại và human review phải được ghi thực. Báo cáo không approve hoặc sửa artefact.

## 7. MAJOR findings

### OE-IR-M01 — State graphs có dead-end và thiếu đường rollback/recovery

**Checks:** 1, 8, 9, 13.

Các dead-end/illegal-path đáng kể:

- `OWNERSHIP_TRANSFER: ACCEPTED -> COMPLETED` là đường duy nhất; nếu recheck phát hiện refund/dispute/recall/stale version thì không có cancel/reject/expire/conflict terminal path.
- `OWNERSHIP_RIGHT: ACTIVE -> TRANSFER_PENDING -> TRANSFERRED` và `PACK_INSTANCE: CLAIMED -> TRANSFER_PENDING -> TRANSFERRED` không có đường trở lại khi transfer bị cancel/reject/expire.
- `GIFT_CLAIM: CLAIM_PENDING` chỉ đi `CLAIMED`; không có failed/cancelled/expired/disputed path sau khi bắt đầu.
- `SUBSCRIPTION: PENDING` chỉ đi `ACTIVE` hoặc `REFUNDED`; không có payment failure/rejected/expired path.
- `OFFLINE_LICENSE: EXPIRING` không có `revoke_license`; recall/member/grant/device revoke xảy ra trong expiring window không có legal transition trực tiếp.
- `PACK_INSTANCE: SUSPENDED` chỉ đi `RECALLED`; không có reinstate/retire/resolved-case path.
- Phase 1 OwnershipRight `PENDING` recovery phụ thuộc transition Phase 2 đang blocked.

**Impact:** Resource có thể bị kẹt, transfer freeze access vô thời hạn, hoặc stale offline license không thể chuyển sang revoked bằng state graph hợp lệ.

### OE-IR-M02 — Recovery được mô tả nhưng API Gap Matrix chưa bao phủ đủ command

**Checks:** 1, 7, 8, 9, 13, 14, 15.

Các gap đã ghi nhận nhưng chưa thực thi được gồm activation status/dispute, grant create/revoke, effective resolver và toàn bộ Phase 2 boundaries. Ngoài ra matrix còn thiếu hoặc chưa tách rõ:

- grant `change/move/suspend/reinstate/expire` dù `OE-SF-003` và state machine có các hành vi này;
- transfer `reject/expire/conflict-resolution` dù state machine có `REJECTED/EXPIRED`;
- offline license `revoke/expire/download/replacement-status`;
- subscription upgrade/downgrade/resume/payment-method paths thuộc in-scope summary;
- customer refund request/chargeback appeal-review path;
- support adjustment `reject/cancel/expire`;
- privacy-safe dispute evidence lifecycle/status.

`PACK_CLAIM_TIMEOUT`, `CLAIM_DISPUTE_REQUIRED` và source conflict vì vậy vẫn đưa người dùng tới recovery không tồn tại.

### OE-IR-M03 — Event matrix chưa đủ và một số event semantics mơ hồ

**Checks:** 5, 8, 9, 12, 13, 15, 21.

- Chỉ `PackActivated` có schema và schema này lại partial/incompatible; mọi event mới đều `MISSING_SCHEMA` hoặc `MISSING_SCHEMA_BLOCKED`.
- Không có event rõ cho PackActivationCredential consumed/revoked/expired, pack claim dispute, HouseholdAccessGrant changed/suspended/expired/reinstated, OfflineLicense expiring/expired/activated hoặc activation status outcome.
- State transition dùng nhiều tên event riêng (`OwnershipCreated`, `GiftClaimStarted`, `OfflineLicenseExpired`, v.v.) trong khi Event Matrix dùng aggregate event khác (`OwnershipRightCreated`, `GiftStateChanged`) mà chưa có mapping/version contract.
- `SupportAdjustmentApproved` được mô tả trigger cho cả approval hoặc rejection; payload có `decision` nhưng event name dễ khiến consumer áp dụng sai nếu schema/consumer guard chưa tồn tại.
- Refund/recall/transfer ordering giữa workflows chỉ là prose; không có published envelope/schema/partition/version contract.

### OE-IR-M04 — Secret hygiene đúng hướng nhưng chưa enforce/verify ở contract và test layer

**Checks:** 5, 6, 7, 15, 16.

- FRS/Use Cases/BR cấm plaintext secret trong database, audit, log, analytics, trace, fixture, screenshot và support attachment.
- Flutter prototype chỉ hiển thị dấu chấm; không phát hiện secret thật trong visible/accessibility copy.
- Tuy nhiên OpenAPI field `activation_code` là inline string thông thường, không có purpose-bound schema, secret classification/no-log metadata hoặc claimant binding.
- Không có contract/negative test chứng minh access log, exception log, APM trace, request dump, analytics và support attachment redaction.
- Credential digest/key version/retention và claim-state owner vẫn mở.

Kết luận: không phát hiện leak trong BA visual, nhưng chưa thể kết luận production secret-safe.

### OE-IR-M05 — Claim-dispute privacy chưa có field-level boundary; actor của `F-023` bị trộn plane

**Checks:** 7, 12, 14, 17, 18.

- Copy và rules không hiển thị claimant name, Household, contact, device, order hoặc exact claim time; đây là kiểm soát tốt.
- `OE-ODG-007` về proof, reviewer và retention còn mở; dispute API/event/schema và evidence state machine chưa tồn tại.
- Chưa có projection/field allowlist riêng cho requester, Support và Security.
- Screen `F-023` ở plane `PARENT` nhưng ghi actor chính `R-OWNER;R-SUPPORT_LIMITED`; `R-SUPPORT_LIMITED` không phải canonical actor và Support phải dùng operator/case-scoped masked projection riêng, không dùng cùng family screen actor boundary.
- `F-023` CTA dẫn tới một intake đang blocked, nên visual chỉ chứng minh safe handoff copy, không chứng minh dispute workflow privacy.

### OE-IR-M06 — Transfer chưa cấm chuyển ChildProfile history/progress sang owner mới

**Checks:** 1, 7, 11, 22.

- Transfer privacy chỉ cấm hiển thị Household, child, device, payment và other entitlement data.
- Không có rule, data-impact row, transaction side effect hoặc event field quy định tách/unlink ChildProfile learning/play history, progress, prior child scope và family activity khỏi OwnershipRight được transfer.
- Old grants/licenses được đề cập, nhưng history/progress không phải grant/license và có thể bị implementation gắn nhầm theo pack/ownership lineage.

**Impact:** Recipient có thể nhận hoặc suy ra lịch sử trẻ của Household cũ; source owner có thể mất hoặc chuyển nhầm dữ liệu trẻ không thuộc đối tượng transfer.

### OE-IR-M07 — Support/operator SoD chưa canonical; Co-admin open policy vẫn được encode như actor

**Checks:** 12, 20, 22.

- `OE-SF-010`, BR-SUPPORT và state graph yêu cầu proposer khác approver, Support không direct grant và Agent denied; hướng thiết kế đúng.
- `OE-ODG-020` vẫn mở về action nào bắt buộc dual approval; Permission Delta chỉ là `BA_DELTA_ONLY/BLOCKED_OWNER_DECISION`, chưa phải canonical command matrix.
- Canonical `operations/Permission_Matrix.csv` chỉ dùng `ALLOW/LIMITED` thô cho Support, transfer/refund/support, không đủ resource guard/SoD/field masking.
- `HOUSEHOLD_ACCESS_GRANT` transitions vẫn liệt kê `R-COADMIN` trong `authorized_actor` khi `OE-ODG-008` yêu cầu DENY cho tới decision.
- Recall approval authority cũng chưa chốt; service/human author–approver separation chưa có canonical permission contract.

Không có Owner Decision row nào bị đổi sang approved, nhưng actor list có thể bị consumer hiểu như policy đã chốt.

### OE-IR-M08 — Error mapping và screen state applicability không khớp use case

**Checks:** 14, 17, 18, 21.

- `F-025` và `F-045` dùng nguyên bộ activation errors (`PUBLIC_CARD_ID...`, invalid secret, claimed-other) thay vì ownership/entitlement/grant errors như `OWNERSHIP_NOT_FOUND`, `ENTITLEMENT_SOURCE_UNAVAILABLE`, `HOUSEHOLD_ACCESS_DENIED`, stale source hoặc partial resolver failure.
- `F-045` đánh `OFFLINE`, `PERMISSION_DENIED` và `ERROR_RECOVERABLE` là `NOT APPLICABLE`, dù đây là data-bearing ownership/access query, có retryable `ENTITLEMENT_SOURCE_UNAVAILABLE`, authenticated scope và cache/offline behavior.
- `F-020/ERROR_BLOCKING` gộp rate limit, server block và audit failure nhưng các recovery/commit guarantees khác nhau.
- `F-018/F-019/F-021/F-022/F-023` giữ error table rộng hơn state applicability; requirement không nói rõ error nào chuyển sang screen khác.
- Primary CTA trong một số requirement chỉ mô tả rendered error state (`F-045: Thử lại`) chứ không mô tả canonical default screen action.

### OE-IR-M09 — Cross-artifact trace/data vocabulary còn mismatch

**Checks:** 1, 9, 13, 15, 21.

- Data Impact dùng OwnershipRight terminal `ARCHIVED`, trong khi State Transitions dùng `RETIRED` và không có `ARCHIVED`.
- Offline Use Case khai `CAP-06;CAP-08;CAP-11`, trace row dùng `CAP-06;CAP-15`; Recall Use Case khai `CAP-06;CAP-07;CAP-13;CAP-17`, trace row dùng `CAP-06;CAP-15;CAP-17`.
- Initial Traceability tách access/subscription thành `UC-ENT-002`, trong khi module gom toàn bộ Phase 2 dưới canonical `UC-ENT-001`; governance gap được thừa nhận nhưng chưa reconcile.
- `F-024` xuất hiện trong Household Access trace nhưng không có screen deliverable trong current visual matrix.
- State transition event names và Event Matrix names không đồng nhất; source contract “Offline Contract” trong trace không trỏ tới artefact tồn tại.
- Phase 1 trace thiếu một số BR/error/state edges đã được self-review trước đó ghi nhận; Phase 2 trace vẫn chỉ là subflow-level, không state/scenario-level.

## 8. MINOR findings

### OE-IR-N01 — Baseline/phase/visual metadata không đồng nhất

- FRS ghi candidate baseline `OWNERSHIP-ENTITLEMENT-PHASE2-0.2` và phase `PHASE_1_AND_PHASE_2_DOCUMENTATION`; ba Phase 1 Use Cases vẫn ghi `PHASE1-0.1`.
- FRS/Use Cases ghi visual `NOT IN PHASE 1/2`, trong khi Visual Batch A artefacts hiện đã tồn tại nhưng FRS metadata không chỉ ra đây là later overlay hay superseding evidence.
- Review consumer không có một baseline manifest giải thích phiên bản nào bao gồm FRS, Use Cases, matrices và visual batch.

### OE-IR-N02 — Một số error copy chưa có next step/recovery cụ thể

- `OWNERSHIP_NOT_FOUND`, `SUBSCRIPTION_NOT_FOUND`, `GIFT_NOT_FOUND`, `ENTITLEMENT_NOT_FOUND` và `SERVICE_PERMISSION_DENIED` không cho người dùng một bước tiếp theo đủ cụ thể hoặc điều kiện để retry/support.
- `PACK_NOT_ELIGIBLE`, `PACK_CLAIM_CONFLICT`, `GIFT_ALREADY_CLAIMED`, `PAYMENT_SOURCE_UNVERIFIED`, `TRANSFER_NOT_ALLOWED` và `REFUND_NOT_ALLOWED` còn `support_case_required=MAYBE`.
- Message/action có thể privacy-safe nhưng recovery classification chưa deterministic.

### OE-IR-N03 — Audit cho resolver reads và cross-scope denials chưa deterministic

Mutation đều yêu cầu audit/ledger/outbox tốt. Tuy nhiên `OE-SF-003` chỉ nói resolver reads “may use” minimized telemetry và sensitive denial audit theo security policy; chưa nêu chính xác read/denial nào bắt buộc audit, retention/correlation nào áp dụng và cách tránh log ChildProfile scope quá mức.

### OE-IR-N04 — Phase label của gap dependencies có thể làm bộ lọc coverage bỏ sót Phase 1

API/Event/Data/Permission matrices đang mang phase chủ yếu `PHASE_2`, nhưng Phase 1 trace phụ thuộc trực tiếp các row `API-OE-001..009`, `EV-OE-001..006` và logical model tương ứng. Công cụ lọc `phase=PHASE_1` có thể báo không có dependency hoặc bỏ sót blocker.

## 9. OBSERVATIONS

### OE-IR-O01 — Domain draft tách OwnershipRight và Household access đúng

FRS, BR-OWN, BR-GRANT và Use Cases không dùng HouseholdMembership/HouseholdAccessGrant để đổi owner. Membership revoke hoặc rời Household không xóa ownership. Đây là điểm đạt ở requirement layer, chưa bù cho contract/principal blockers B02/B03.

### OE-IR-O02 — Pack activation prose có atomicity/idempotency/concurrency tốt

`OE-SF-002` mô tả exactly-one winner, same-intent replay, different-intent conflict, same-account replay, cross-account privacy response, timeout-after-commit và rollback khi audit/outbox thất bại. Thiếu hụt nằm ở state/aggregate/API/test contract, không nằm ở ý định BA.

### OE-IR-O03 — Không phát hiện raw secret hoặc claimant identity trong visual candidates

- Prototype dùng dấu chấm, không dùng secret fixture thật.
- Camera frame được mô tả transient, không persist.
- 128 PNG đã kiểm tra không chứa claimant name, Household, device, order, exact claim time hoặc raw secret.
- `validate-batch-a.cjs` đạt UTF-8/copy/manifest/file/contrast structural gates.

Đây không phải kết luận production log-safe; xem M04.

### OE-IR-O04 — Subscription expiry giữ owned digital core

FRS §24, BR-SUB/BR-ENT và `OE-SF-004` đều yêu cầu resolver đánh giá owned/shared source còn lại và không xóa nội dung đã mua khi subscription past due/cancel/expire. Không phát hiện rule prose nào cho phép subscription expiry xóa ownership.

### OE-IR-O05 — Offline License có đúng các thuộc tính nền tảng

Requirement yêu cầu signed artifact, source/device/member/Household/ChildProfile scope tối thiểu, server-derived expiry, revocation version, signature verification và không biến cache/device thành ownership. Exact TTL/propagation/schema vẫn blocked.

### OE-IR-O06 — Không phát hiện dark pattern trong 32 rendered states

Các candidate đã xem có một CTA chính, secondary action rõ, không giá/upsell/scarcity/urgency/review/trust badge giả, không commerce hướng tới trẻ, không autoplay/infinite feed. Kết luận chỉ áp dụng state đã render; blocked/default/phase 2 screens chưa thể đánh giá.

### OE-IR-O07 — Owner Decision và human visual approval chưa bị đổi status thành approved

- Tất cả module-local decision gaps vẫn `OPEN_OWNER_DECISION_REQUIRED`.
- Manifest và Screen Requirement giữ human visual approval `PENDING/UNASSIGNED`; không có approved baseline.
- Không phát hiện Codex/AI Agent tự đổi Owner Decision sang `APPROVED`.

Việc encode `R-COADMIN` hoặc policy candidate trong draft actor fields vẫn là risk tại M07, không được diễn giải là approval.

## 10. Required gates before any approval

Các mục dưới đây là gate cần owner có thẩm quyền xử lý, không phải thay đổi được thực hiện bởi review này:

1. Resolve formal ownership principal và independent ownership-holder authorization mapping với Identity & Household.
2. Phê duyệt deterministic source/restriction precedence matrix.
3. Khóa PackActivationCredential/PackInstance aggregate owner, lifecycle và status/dispute recovery.
4. Resolve lifecycle/compensation decisions cho purchase timing, grant, gift, transfer, offline, refund/chargeback, recall và Support Adjustment.
5. Lập versioned API/event/schema compatibility plan; không dùng generic entitlement/activation contract hiện hành như production authority.
6. Đóng các state dead-end và recovery path trước khi implementation.
7. Bổ sung Gherkin happy/alternative/negative/concurrency/security/privacy và trace đến test/task thật.
8. Sửa semantic state/copy/evidence gaps qua quy trình owner/human review; hoàn tất accessibility/device review và human visual approval.
9. Security/Privacy review riêng cho logging/redaction, dispute evidence, ChildProfile history transfer và operator SoD.

## 11. Verification performed

- Parse được toàn bộ CSV module bằng UTF-8.
- Mọi error code được mười Use Case tham chiếu đều tồn tại trong module Error Catalogue.
- Không có acceptance feature của Ownership & Entitlement trong `tests/acceptance`.
- Chạy `node prototypes/ownership-entitlement/validate-batch-a.cjs`: PASS với 8 manifest, 120 state rows, 32 rendered states, 19 blocked states, 128 PNG, UTF-8/copy/contrast structural gates; human approval vẫn `PENDING`.
- Kiểm tra trực quan contact sheet và representative PNG cho activation intro, permission, manual input, loading, offline, recalled, already-self, claimed-other và Ownership Center states.
- Không sửa FRS, Owner Decision, contract, screen requirement, prototype, manifest, traceability, test hoặc code.

## 12. Review statement

Đây là independent review và **không phải approval**. Báo cáo không tự chốt policy, không thay đổi Owner Decision, không sửa FRS và không cấp trạng thái approved cho requirement, contract, visual baseline hoặc implementation.
