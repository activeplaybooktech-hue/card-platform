# Offline Content & Licensing — Functional Requirement Specification

- Status: `READY_FOR_FINAL_HUMAN_VISUAL_APPROVAL`
- Baseline: `OFFLINE-CONTENT-LICENSING-1.0`
- Capability: `CAP-08`
- Feature: `PACK-001`
- Use Case: `UC-PACK-001`
- Module owners: `MOD-RELEASE; MOD-PACK; MOD-ENT`
- Dependencies: `MOD-IAM; MOD-AUDIT; MOD-SAFETY; Family Runtime`
- Requirement owner: `Product Owner`
- Mobile reviewer: `Codex — Senior Offline Architect / Mobile Reliability Review`
- Security reviewer: `Codex — Content Security Review`
- BA reviewer: `Codex — Independent BA Review`
- UX reviewer: `Codex — Active Playbook / Child-Safety Review`
- Product Owner decision authority: `docs/decisions/OFFLINE_CONTENT_LICENSING_PRODUCT_OWNER_DECISION_2026-07-23.md`
- Human visual approval: `PENDING`; 60 deterministic P0 renders and technical reviews are ready
- Approval date: `PENDING_HUMAN_VISUAL_APPROVAL`
- Production implementation: `NOT_AUTHORIZED_BY_THIS_DOCUMENTATION_TASK`

## 1. Purpose

Đặc tả ranh giới, lifecycle và invariant có thể kiểm thử cho nội dung ngoại tuyến. Baseline này khóa việc phân biệt:

```text
Release Manifest
        !=
Offline Pack Manifest
        !=
Download Job
        !=
Installed Pack
        !=
Offline License
        !=
Effective Entitlement Decision
```

Tài liệu không sửa OpenAPI, JSON Schema, database, migration, RLS, application code, storage/CDN hoặc signing provider. Những contract còn thiếu được ghi trong `API_Gap_Matrix.csv` và `Event_Matrix.csv`.

## 2. Source precedence

1. `AGENTS.md` và `docs/requirements/AGENTS.md`.
2. Owner Decision đã `APPROVED` và ADR đã `ACCEPTED`.
3. `IDENTITY-HOUSEHOLD-1.1`.
4. `OWNERSHIP-ENTITLEMENT-1.0`, đặc biệt `OE-SF-007` và `OE-SF-009`.
5. Catalogue/Order/Payment FRS cho verified commerce/fulfilment fact; authority hiện hành là decision `APPROVED_FOR_DOCUMENTATION_BASELINE`, không phải production implementation approval.
6. Business Rules, Effective Entitlement merge matrix và State Transition Matrix canonical.
7. Versioned OpenAPI, JSON Schema, Event Catalogue và Data Dictionary.
8. Final Production Specification.
9. Tài liệu nghiên cứu chỉ cung cấp rationale; không tự trở thành product behavior.

Contract inventory được đối chiếu với `master/a94c671` ngày `2026-07-23`. Candidate Ownership/Entitlement 1.2 được ghi nhận nhưng không được coi là released contract. Nếu worktree không chứa artefact đã merge, `git show master:<path>` là bằng chứng đọc; việc tích hợp Git thuộc task riêng.

Trong package module này, source of truth P0 theo thứ tự là Product Owner Decision Record, `P0_Decision_Status.csv`, FRS này, `Business_Rules.csv`, `State_Transitions.csv`, `Cross_Module_Contract_Boundaries.md`, contract gap matrices, acceptance features, P0 traceability và screen manifest/evidence. `Owner_Decision_Gaps.csv` là inventory lịch sử của câu hỏi trước quyết định; trạng thái P0 hiện hành nằm trong `P0_Decision_Status.csv`.

## 3. Canonical concept boundaries

| Concept | Owner | Authoritative purpose | Explicitly is not |
|---|---|---|---|
| `ReleaseManifest` | `MOD-RELEASE` | Snapshot bất biến của release đã qua gate, exact artifact versions và integrity references | Pack trên device; download; license; entitlement |
| `OfflinePackManifest` | `MOD-PACK` | Mô tả một content pack phát hành: files, sizes, media types, digests, compatibility và signature envelope | Release approval; download progress; installed state; user right |
| `DownloadJob` | Device delivery coordinator | Tiến trình tạm thời vận chuyển bytes vào staging slot; resume/retry/cancel/progress | Installed Pack; activation; entitlement; ownership |
| `InstalledPack` | Device pack registry | Logical local pack slot giữ atomic active-generation pointer và trạng thái usable/suspended/fallback | Published Release; Download Job; Offline License; entitlement source; mutable content generation |
| `OfflineLicense` | `MOD-ENT` authorization + signing service | Credential dẫn xuất, signed, device/source/scope-bound, có thời hạn và revocation version | OwnershipRight; HouseholdAccessGrant; pack bytes; Effective Entitlement |
| `EffectiveEntitlementDecision` | `MOD-ENT` resolver | Kết quả đánh giá server-side từ authoritative sources, scope, policy, recall và versions | File, manifest, license token, Installed Pack hoặc ownership mới |

`InstalledPackVersion` là entity nội bộ của Installed Pack registry cho immutable generation `STAGED/VERIFYING/VERIFIED/ACTIVATING/ACTIVE/RETAINED_LKG/...`; nó không phải concept thứ bảy thay thế `InstalledPack`. Các ID của sáu concept không được tái sử dụng lẫn nhau. Không concept nào được suy ra chỉ từ sự tồn tại của file trên device.

Canonical event `PackActivated` hiện mang nghĩa physical claim/entitlement activation ở `MOD-ENT`; nó không phải atomic activation của `InstalledPack` trên device. FRS giữ nguyên contract hiện có và chỉ ghi candidate `InstalledPackActivated` trong Event Matrix. Mọi đổi tên hoặc versioning event cần một contract task riêng.

## 4. Relationship and authority model

```text
ReleaseManifest
  contains exact reference
  -> OfflinePackManifest
       instructs transport/verification
       -> DownloadJob
            writes only to staging generation
            -> InstalledPack(STAGED)
                 verify manifest signature + every declared file digest
                 -> InstalledPack(VERIFIED)
                      atomic compare-and-swap active pointer
                      -> InstalledPack(ACTIVE)

Authoritative entitlement sources + Household/member/child/device scope
  + policy/authorization/revocation versions
  + effective recall/restriction
  -> EffectiveEntitlementDecision
       permits issuance/refresh
       -> OfflineLicense
            authorizes use of the matching ACTIVE InstalledPack
```

Integrity và authorization là hai gate độc lập:

- Pack integrity hợp lệ không tạo quyền sử dụng.
- Offline License hợp lệ không hợp thức hóa pack sai signature/checksum.
- Effective Entitlement Decision hợp lệ không chứng minh asset đã download/install.
- Published Release không chứng minh device đã nhận hoặc activate pack.

## 5. Core invariants

### 5.1 Ownership and entitlement

1. `MOD-PACK`, Download Job, Installed Pack và Offline License không được tạo, chuyển hoặc xóa `OwnershipRight`.
2. Offline module không tự resolve entitlement. Nó chỉ dùng `EffectiveEntitlementDecision` hoặc signed Offline License được phát hành bởi boundary có thẩm quyền.
3. Device, cache, manifest, public identifier và possession of bytes không phải ownership proof.
4. Xóa cache/Installed Pack không xóa entitlement, ownership, activation ledger hoặc audit.

### 5.2 Release and pack integrity

1. Published Release và Installed Pack là hai aggregate khác nhau.
2. Download hoàn tất chỉ chuyển Download Job sang `DOWNLOADED`; không tự tạo `VERIFIED` hoặc `ACTIVE`.
3. Installed Pack chỉ `VERIFIED` khi:
   - Offline Pack Manifest thuộc một Published Release được phép;
   - manifest signature hợp lệ theo trusted key/version;
   - identity/version/compatibility claims hợp lệ;
   - mọi file bắt buộc tồn tại đúng path, length và digest;
   - không có file/path ambiguity hoặc undeclared executable behavior.
4. Pack chỉ `ACTIVE` bằng một atomic active-generation pointer swap sau verification thành công.
5. Child Runtime chỉ đọc immutable `ACTIVE` generation snapshot. Không đọc staging path hoặc từng file tải dở.
6. Update mới không sửa generation đang active. Failure ở download, install, verify hoặc activation giữ nguyên active/LKG trước đó.
7. Mỗi active session pin `installed_pack_id + generation + release_id + license/evaluation snapshot`. Cleanup không xóa generation đang được pin.

### 5.3 License, time and recall

1. Offline License chỉ chứa claims tối thiểu: opaque subject/scope/device/source/pack references, issued/expiry, policy/authorization/revocation versions, audience, key/version và lineage.
2. Không chứa child nickname, ngày sinh, child history, owner contact, payment data, activation secret, precise location hoặc unrestricted device fingerprint.
3. Device wall clock không phải nguồn thời gian tuyệt đối. Validation phải kết hợp signed server time/evaluation time, last securely observed time, monotonic elapsed evidence khi platform hỗ trợ và bounded policy.
4. Clock rollback/skew/tamper không được kéo dài license. Khi không thể xác định an toàn, fail closed cho việc bắt đầu capability bị ảnh hưởng nhưng không xóa pack hoặc phá active session.
5. Effective recall/restriction có precedence cao hơn cached allow cho đúng affected resource/capability.
6. Recall không xóa ownership provenance và không tự quyết định compensation.
7. Không claim rằng offline revoke có hiệu lực tức thời trước khi device quan sát version mới. Khi reconnect/sync, stale license/cache không được thắng monotonic recall/revocation version.

### 5.4 Child runtime

1. Không có generative AI, provider credential hoặc provider route trong offline runtime.
2. Child Play không hiển thị giá, paywall, subscription upsell, signature/checksum details hoặc lỗi kỹ thuật phức tạp.
3. Nếu active snapshot không còn an toàn/usable, Child Play dùng approved local fallback hoặc đóng nhẹ qua `SCREEN_HANDOFF`; recovery kỹ thuật chuyển sang Parent/Trust Layer.
4. Không autoplay và không chuyển trực tiếp sang episode khác.

## 6. Operational state model

### 6.1 Download Job — transport only

```text
CREATED -> QUEUED -> PREPARING -> DOWNLOADING -> DOWNLOADED
              |          |             |
              |          |             +-> PAUSED -> PREPARING
              |          +-> WAITING_FOR_NETWORK/STORAGE/PERMISSION -> PREPARING
              |          +-> FAILED_RETRYABLE -> QUEUED
              +-------------------------------------------> CANCELLED
              +-------------------------------------------> BLOCKED
              +-------------------------------------------> FAILED_TERMINAL

DOWNLOADED -> terminal transport outcome only
```

`DOWNLOADED` là terminal transport outcome có `DownloadReceipt`. Download Job không đi vào `VERIFYING`, `INSTALLING` hoặc `ACTIVE`; các bước đó thuộc `IntegrityVerification`, `InstalledPackVersion` và atomic `InstalledPack` pointer. `DOWNLOADED` không đồng nghĩa `INSTALLED`, `VERIFIED`, `ACTIVE` hoặc `LICENSED`.

### 6.2 Installed Pack slot và immutable version

```text
InstalledPackVersion:
NONE -> STAGED -> VERIFYING -> VERIFIED -> ACTIVATING -> ACTIVE
                   |              |              |
                   +-> QUARANTINED+              +-> VERIFIED (recovery before commit)
                                                 +-> ACTIVE (recovery after commit)

ACTIVE -> RETAINED_LKG -> EVICTABLE -> REMOVED
ACTIVE/RETAINED_LKG -> CORRUPT_DETECTED -> QUARANTINED

InstalledPack slot:
NONE -> ACTIVE
ACTIVE --atomic update/rollback--> ACTIVE
ACTIVE -> SUSPENDED -> ACTIVE/SAFE_FALLBACK
ACTIVE/SAFE_FALLBACK -> REMOVED
```

- `InstalledPack.ACTIVE` là pointer tới đúng một complete `InstalledPackVersion` generation cho một logical pack slot.
- Activation transaction không mutate generation cũ.
- Generation chỉ `EVICTABLE` khi không active, không LKG bắt buộc và không được session pin.

### 6.3 Offline License

```text
ISSUED -> ACTIVE -> EXPIRING -> REPLACED
              |          +-> EXPIRED
              +-> REVOKED
              +-> INVALID
```

Replacement dùng monotonic lineage/version và candidate contract event `OfflineLicenseReplaced`; `OfflineLicenseStateChanged` ghi projection transition. Stale refresh không supersede revoke/recall đã commit.

## 7. Atomic activation transaction

Preconditions:

- Installed Pack ở `VERIFIED`;
- exact manifest/release/pack/generation identity khớp;
- compatibility và minimum-safe-version guard đạt;
- `EffectiveEntitlementDecision`/Offline License cho phép capability tại evaluation snapshot;
- recall/revocation versions không stale;
- active-session/LKG retention guard đã được tính.

Transaction logic:

1. Đọc active pointer và expected registry version.
2. Revalidate immutable verification receipt và current safety/revocation guard.
3. Ghi registry record cho target generation.
4. Compare-and-swap active pointer từ expected generation sang target generation.
5. Ghi activation receipt/audit atomically với pointer state.
6. Chỉ báo success sau durable commit.
7. Consumer mở session mới chỉ đọc pointer sau commit.

Nếu bất kỳ bước nào thất bại, pointer cũ giữ nguyên. Cleanup staging là retryable và không thuộc success transaction.

## 8. Recall precedence

Precedence khi đánh giá khả năng sử dụng:

```text
Effective safety recall/block
  > current revocation/authorization version
  > Offline License allow
  > cached Effective Entitlement allow
  > Installed Pack ACTIVE state
  > bytes present on device
```

Precedence này chỉ áp dụng đúng affected scope. Unaffected source/resource tiếp tục được resolver đánh giá độc lập theo `OE-ODG-009`.

Đối với session đang active:

- Không tự xóa bytes hoặc crash player.
- Safety policy quyết định `CONTINUE_TO_SAFE_BOUNDARY`, `IMMEDIATE_SAFE_STOP` hoặc `BLOCK_NEXT_START`.
- Ma trận severity/action P0 được ký tạm thời tại `OCL-OD-014`: `CRITICAL_IMMEDIATE`, `HIGH_SAFE_BOUNDARY`, `STANDARD_BLOCK_NEXT_START`. Safety/Security release review vẫn bắt buộc.

## 9. Time evaluation requirements

Thiết kế phải chống việc kéo dài quyền bằng chỉnh device clock:

- Server tạo `issued_at`, `expires_at` và version claims.
- Device lưu last securely observed server time/evidence cùng license lineage.
- Clock lùi trước trusted observation không làm license “trẻ lại”.
- Monotonic elapsed time chỉ là evidence trong cùng boot/platform guarantee; không tự là global trusted time.
- Khi evidence mâu thuẫn hoặc platform reset, runtime chuyển sang bounded degraded decision và yêu cầu refresh ở Parent Layer.
- Không dùng RFC 3161 như production dependency nếu chưa có Owner/Architecture decision.

Trusted-time P0 tại `OCL-OD-003` dùng server-derived claims, rollback-resistant last securely observed time và same-boot monotonic evidence. Evidence mâu thuẫn/không đủ chặn new affected start và yêu cầu Parent refresh; không xóa pack hoặc tự phá active session.

## 10. Error behavior

| Error | Domain outcome | Child Runtime | Parent/Trust Layer |
|---|---|---|---|
| Manifest signature/schema invalid | Quarantine target; keep active/LKG | Approved fallback/handoff | Giải thích pack chưa thể xác minh; chờ version đã sửa và ký, không retry bytes mù |
| File digest mismatch | Quarantine corrupt generation; resumable redownload | Không expose partial asset | Hiển thị tải chưa hoàn chỉnh |
| Download interrupted | Pause/retry Download Job | Active pack tiếp tục | Hiển thị progress/resume |
| App version unsupported | Do not activate target | Active compatible pack tiếp tục | Yêu cầu update app, không urgency giả |
| License expired/indeterminate time | Block new affected start; retain bytes | Handoff/fallback không-commerce | Yêu cầu kết nối xác nhận quyền |
| Recall observed | Apply exact safety action | Không paywall/technical dump | Safety guidance và support path |
| Activation CAS conflict | Return current committed result/retry | Không thấy partial state | Retry deterministic |
| Insufficient storage | Do not evict pinned/active/LKG implicitly | Current session unaffected | Cho adult chọn cleanup an toàn |

## 11. Privacy, security and audit

- Manifest/pack là common released content, không chứa family/child/session history.
- Offline License token không ghi log; audit chỉ dùng opaque reference/digest và allowlisted metadata.
- Signing private key không nằm trong client, repository, database row hoặc log.
- Path validation phải ngăn traversal, duplicate normalized path và overwrite ngoài staging root.
- Verification receipt gắn exact manifest digest, file-set digest, release/pack/generation identity, verifier version và result.
- Security event không được lộ claimant, internal risk rule hoặc key material cho child/user không có quyền.

## 12. UI and Active Playbook boundary

`ODG-009` đã xác lập `F-*` là namespace canonical. `FA-PACK-001` crosswalk one-to-one sang P0 screen `F-026`; các `OCL-P-*` là state/journey candidates bên trong `F-026`, không phải Screen ID canonical mới. `F-042` vẫn thuộc Identity/Device và không bị Offline module chiếm quyền.

- Parent pack management là Trust Layer.
- Child Play chỉ nhận `ACTIVE_USABLE`, `SAFE_FALLBACK` hoặc `SAFE_STOP_REQUIRED`; không nhận raw technical/licensing error.
- P0 `F-026` phải có đủ 15-state applicability matrix, accessibility, trust, child-safety, ethical-conversion, deterministic renders và human visual approval.
- Requirement: `screens/F-026.md`.
- Prototype: `prototypes/offline-content-licensing/F-026/index.html`.
- Manifest: `design/screens/offline-content-licensing/F-026/screen-manifest.json`.
- Evidence: 15 state × 4 viewport = 60 PNG; toàn bộ có exact dimension và SHA-256 inventory.
- Technical accessibility/trust/child-safety/ethical-conversion review: `PASS`.
- Trạng thái visual hiện tại: `PENDING_HUMAN_REVIEW`; Codex không tự approve visual baseline.

Operational diagram ở §4 và state model ở §6 là evidence phù hợp cho workflow nền không có UI.

## 13. Research rationale

Các nguồn sau cung cấp rationale, không tự thay Owner Decision:

- [The Update Framework Specification](https://theupdateframework.github.io/specification/): signed/versioned metadata và phòng rollback/freeze/mix-and-match.
- [Uptane Standard](https://uptane.org/docs/1.0.0/standard/uptane-standard): tách metadata/image, verify full image, dùng secure or securely attested time và không để failed update thành unrecoverable.
- [Android A/B system updates](https://source.android.com/docs/core/ota/ab): ghi vào inactive slot, verify trước khi chuyển active, giữ slot cũ làm fallback.
- [RFC 8785 — JSON Canonicalization Scheme](https://www.rfc-editor.org/info/rfc8785/): canonical JSON representation cho hashing/signing lặp lại xác định.
- [RFC 3161 — Time-Stamp Protocol](https://datatracker.ietf.org/doc/rfc3161/): trusted timestamp là một building block; chưa được chọn làm dependency.
- [OWASP Mobile Application Security](https://cheatsheetseries.owasp.org/cheatsheets/Mobile_Application_Security_Cheat_Sheet.html): không tin client cho authorization; bảo vệ token/key và kiểm tra storage integrity.

## 14. Owner decision status

Xem `P0_Decision_Status.csv` và Product Owner Decision Record ngày `2026-07-23`. Toàn bộ 24 quyết định P0 là `CLOSED_*` hoặc `PROVISIONAL_PRODUCT_OWNER_SIGNED`. `Owner_Decision_Gaps.csv` được giữ làm inventory lịch sử, không phải status authority sau khi Product Owner đã ký. Ba quyết định P1 vẫn `OPEN_NON_BLOCKING` và không được hard-code:

- provider/KMS/HSM và root-trust distribution implementation;
- platform filesystem/keystore adapter chi tiết;
- numeric storage/performance/SLA targets;
- telemetry retention duration;
- codec/quality profile;
- production rollout cohort và provider procurement.

## 15. Acceptance, NFR and traceability

- Acceptance: 18 feature files, 110 scenarios under `tests/acceptance/offline_content_licensing/`.
- Gherkin/documentation validator: `tests/acceptance/offline_content_licensing/validate-offline-content-licensing.cjs`.
- Item-level coverage: `Use_Case_Coverage_Matrix.csv` maps contiguous `OCL-REQ-001` through `OCL-REQ-210`; 210/210 are `COVERED`.
- P0 traceability: `docs/traceability/OFFLINE_CONTENT_LICENSING_P0_TRACEABILITY.csv`; 12/12 use cases are `COMPLETE_P0`.
- Prior trace inventory: `docs/traceability/Offline_Content_Licensing_Traceability.csv`.
- Business Rules: `Business_Rules.csv`.
- State transitions: `State_Transitions.csv` — transport/install/version/slot/update/rollback/key/incident lifecycles tách riêng.
- API capability gaps: `API_Gap_Matrix.csv`.
- Candidate events: `Event_Matrix.csv`.
- Logical data impact: `Data_Impact_Matrix.csv`.
- Retry/recovery: `Retry_and_Recovery_Policy.md`.
- Cross-module boundary: `Cross_Module_Contract_Boundaries.md`.
- NFR measurement: `NFR_Measurement_Plan.md`.
- Screen evidence: `F-026` requirement, manifest, 60 PNGs and `F-026_RENDER_INVENTORY.csv`.
- Independent reviews: `docs/reviews/OFFLINE_CONTENT_LICENSING_INDEPENDENT_REVIEW.md`, resolution/final review and `docs/reviews/F-026_SCREEN_REVIEW.md`.

## 16. Definition of Ready

- Six concepts have unique ownership, identity and lifecycle.
- All P0 Owner Decisions are closed or Product Owner-signed provisional; P1 remains explicitly non-blocking and cannot be hard-coded.
- OpenAPI/schema/event changes receive a separately authorized versioned contract task.
- Mobile filesystem/keystore capabilities are validated per supported platform.
- Recall/session safety policy is approved.

## 17. Definition of Done

- No test can confuse download completion with activation.
- Corrupt, unsigned, partial, incompatible or recalled target never becomes active.
- Failed update preserves prior active/LKG.
- Activation is atomic and Child Runtime sees one immutable snapshot.
- Offline License never creates ownership or independently decides entitlement.
- Recall/revocation versions beat stale cached allows.
- Clock rollback cannot extend authorization.
- Active-session content is not evicted.
- Negative/security acceptance scenarios pass.
- Runtime implementation and versioned contract release remain separate downstream gates.
- Human visual approval is the only remaining approval gate for this documentation baseline; it is not a technical BLOCKER/MAJOR finding and Codex cannot self-close it.
