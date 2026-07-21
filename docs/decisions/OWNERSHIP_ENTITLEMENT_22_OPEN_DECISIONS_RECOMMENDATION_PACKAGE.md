# Ownership & Entitlement — Recommendation Package for 22 Open Owner Decisions

Status: `PROPOSED_FOR_OWNER_REVIEW`  
Decision authority: Product Owner và các đồng chủ sở hữu được nêu trong từng quyết định  
Decision status changed by this document: `NONE`  
FRS changed by this document: `NONE`  
Review date: `2026-07-20`

Outcome recorded: Product Owner approved all 22 IDs on `2026-07-21`, with the refund policy replaced by **no voluntary/change-of-mind refund in consumer v1**. The authoritative outcome and legal/implementation boundaries are in `docs/decisions/OWNERSHIP_ENTITLEMENT_22_DECISIONS_RECORD_2026-07-21.md`; this proposal remains unchanged review evidence and is not the final decision source.

> Đây là bản chốt **đề xuất** để Owner review, không phải quyết định đã duyệt và không phải tư vấn pháp lý. Tất cả 22 dòng vẫn là `[OWNER DECISION REQUIRED]` cho tới khi người có thẩm quyền ghi rõ `APPROVE`, `APPROVE WITH CHANGE` hoặc `REJECT`.

## 1. Kết luận đề xuất

Gói đề xuất chọn một baseline consumer v1 có các đặc tính sau:

1. Quyền đã mua được tạo từ nguồn thương mại/activation đã xác minh, không từ client redirect hoặc Public Card ID.
2. Ownership, quyền dùng trong Household, subscription, gift, offline license và safety restriction luôn là các nguồn/lifecycle riêng.
3. Refund, chargeback, recall và account deletion không xóa lịch sử ownership; chúng tạo adjustment/transition mới và có recovery/appeal.
4. Transfer được phép có kiểm soát, có chấp nhận hai phía, cooling-off, recent-auth và block khi có dispute/refund/recall.
5. Offline access dùng signed license có expiry theo nguồn/rủi ro; thiết bị offline không thể nhận revoke tức thời nên UI và policy không được tuyên bố khác.
6. Support chỉ đề xuất; workflow service áp dụng; ownership-impacting action cần approver độc lập. Agent luôn bị từ chối.
7. Dữ liệu ChildProfile, lịch sử chơi/học và hoạt động Household không bao giờ đi theo ownership transfer.

## 2. Bảng chốt nhanh cho Owner

| ID | Bản chốt đề xuất | Priority | Owner cần đồng ký | Owner review |
|---|---|---|---|---|
| OD-012 | Refund matrix theo lỗi của bên bán, trạng thái fulfillment/activation và mức tiêu thụ; change-of-mind 7 ngày là chính sách tự nguyện, không tuyên bố là quyền luật định chung | P0 | Product; Legal; Commerce/Finance | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OD-015 | Cho transfer đã claim bằng self-service có acceptance hai phía, cooling-off 48 giờ; support chỉ là exception có dual approval | P0 | Product; Entitlement; Legal; Risk/Support | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OD-016 | Offline TTL theo source/risk: owned-owner 30 ngày; Household grant 14 ngày; subscription 7 ngày; temporary access tối đa 72 giờ; safety-sensitive online-only hoặc TTL ngắn hơn | P0 | Product; Entitlement; Security | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OD-042 | Không block quyền xóa vì ownership; cho transfer, relinquish hoặc deactivation; cooling-off 14 ngày; sau đó xóa/unlink dữ liệu cá nhân và giữ ledger tối thiểu đã pseudonymize theo căn cứ lưu trữ | P0 | Product; Legal/Privacy; Identity; Entitlement | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-001 | Hybrid theo channel/product: account-bound D2C tạo PENDING từ verified payment và ACTIVE sau fulfillment; anonymous retail/gift tạo ACTIVE khi private activation | P0 | Product; Commerce; Entitlement | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-002 | Consumer v1 không có B2B/school ownership exception; organization license/seat là model riêng trong phase sau | P0 | Product; Entitlement; School/B2B | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-004 | Credential không hết hạn tùy tiện trước claim khi sản phẩm còn được hỗ trợ; one-time, revocable, replaceable; replacement revoke credential cũ atomically | P0 | Product; Entitlement; Physical; Security | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-005 | Progressive throttling đa chiều: delay sau thất bại; step-up ở ngưỡng 10/24h; activation-only hold/risk review ở 20/24h; không permanent-lock account từ remote failures | P0 | Security/Risk; Product; Support | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-006 | Tiered retention: ownership/accounting ledger 10 năm sau terminal khi có căn cứ; credential metadata 24 tháng sau terminal; failed-attempt evidence 90 ngày; dispute evidence 180 ngày sau close, trừ legal hold | P0 | Legal/Privacy; Finance; Security; Entitlement | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-007 | Dispute cần ít nhất hai proof category độc lập; Support triage và reviewer độc lập; không nhận raw secret; evidence 180 ngày sau close | P0 | Product; Privacy; Risk; Support | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-008 | Co-admin được xem và tạo proposal; Owner PersonAccount phải xác nhận mọi create/change/revoke HouseholdAccessGrant | P0 | Product; Household; Entitlement; Security | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-010 | Entitlement-specific purpose trên Identity step-up: activation/grant mutation tối đa 15 phút; risk event/recovery/new device buộc step-up ngay | P0 | Security; IAM; Entitlement | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-011 | MOD-ENT là authoritative owner của credential và claim state; MOD-PHYSICAL giữ manufacturing/sale/recall provenance; đồng bộ bằng versioned event/outbox | P0 | Architecture; Entitlement; Physical | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-012 | Tối đa 5 active offline-licensed devices cho mỗi OwnershipRight/source trong consumer v1; online trusted-device count không đồng nghĩa license count | P1 | Product; Security; Entitlement | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-013 | Không giới hạn concurrent play trong cùng Household cho owned core ở consumer v1; abuse xử lý bằng grant/device/source guards, không bằng ChildProfile/account limit | P1 | Product; Entitlement; Risk | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-014 | Policy-counted transfer: 1 self-service transfer/OwnershipRight/90 ngày; thêm transfer cần support dual review; block khi refund, chargeback, dispute, recall hoặc legal hold đang mở | P0 | Product; Legal; Risk; Entitlement | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-015 | Gift invitation hết hạn sau 30 ngày và có thể reissue; purchaser được revoke/reassign trước claim; underlying physical credential không hết hạn khi pack còn supported | P1 | Product; Commerce; Entitlement; Privacy | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-016 | Provider-aware grace tối đa 7 ngày; không phát hành offline license mới trong grace; downgrade không xóa data/owned core và cho Owner chọn phần subscription còn giữ | P1 | Product; Commerce; Entitlement; Legal | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-017 | Full refund + accepted physical return chuyển right sang REFUNDED và dừng source access sau commit; partial refund chỉ tác động line/source; goodwill credit không giả làm refund | P0 | Product; Legal; Finance; Entitlement | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-018 | Chargeback mở case và suspend affected source/mutation, không xóa ownership; appeal 30 ngày; permanent source revoke chỉ sau verified outcome + independent approval; reversal phải reinstate | P0 | Finance; Legal; Risk; Entitlement | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-019 | Compensation theo severity: safety block ngay đúng scope; replacement ưu tiên; refund khi replacement không phù hợp/không có; safe digital subset tiếp tục nếu được Safety xác nhận | P0 | Safety; Legal; Product; Finance | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |
| OE-ODG-020 | Không Support actor nào direct-adjust ownership; workflow service áp dụng; dual approval bắt buộc cho ownership/claim/transfer/refund/chargeback/recall exception | P0 | Security; Support; Entitlement; Audit | `[ ] APPROVE [ ] CHANGE [ ] REJECT` |

## 3. Chi tiết quyết định

### A. Commerce, refund và subscription

#### OD-012 — Refund window và partial-refund matrix

**Bản chốt đề xuất**

- Seller fault, hàng sai/khuyết tật/không đúng mô tả hoặc recall: cho refund/replacement theo nghĩa vụ áp dụng, không phụ thuộc việc đã activation; Safety vẫn được block đúng capability ngay.
- Verified payment nhưng chưa fulfillment: full refund tự động.
- Physical change-of-mind: chính sách tự nguyện 7 ngày từ lúc giao, chỉ khi pack chưa mở, credential seal còn nguyên và chưa activation; khách chịu phí hoàn hàng trừ seller fault.
- Digital-only change-of-mind: 7 ngày khi chưa download, activate hoặc play; sau consumption chuyển support review.
- Subscription/service liên tục: cho cancel, chỉ tính phần đã dùng; owned core không bị ảnh hưởng.
- Partial refund theo line item; discount/tax/shipping phân bổ theo rule versioned; refund ledger idempotent và append-only.

**Không chọn:** “No refund after activation” làm mặc định toàn cục vì có thể xung đột seller-fault/defect/recall và làm sai consumer promise. “Refund nhưng luôn giữ toàn bộ ownership” cũng không phù hợp khi hàng đã được trả và tiền đã hoàn đầy đủ.

**Legal gate:** Chính sách 7 ngày là đề xuất thương mại, không được diễn giải là quyền đổi ý luật định chung. Luật hiện hành yêu cầu thông tin giao dịch chính xác, có refund/compensation khi hàng hóa/dịch vụ không đúng cam kết, và có quy tắc riêng cho giao dịch từ xa/dịch vụ liên tục.

#### OE-ODG-016 — Subscription grace và downgrade

**Bản chốt đề xuất**

- Grace chỉ phát sinh khi provider/source fact là `PAST_DUE`, tối đa 7 ngày theo server policy và không vượt effective window do provider xác nhận.
- Trong grace: tiếp tục nội dung subscription đã có; không cấp offline license mới, không mở premium source mới và không che trạng thái thanh toán.
- Cancel-at-period-end giữ subscription đến hết kỳ; expiry chỉ loại subscription source khỏi resolver.
- Downgrade không xóa owned core, ChildProfile data hoặc lịch sử; Owner được chọn resource/subscription slots tiếp tục dùng. Phần vượt giới hạn chuyển read-only/pending-selection, không auto-delete và không dùng urgency/forced upsell.
- Nhắc gia hạn/kết thúc theo nghĩa vụ commerce; Entitlement không tự thu tiền hoặc nhận payment credential.

#### OE-ODG-017 — Refund sau activation

**Bản chốt đề xuất**

- Full refund sau khi hệ thống xác nhận physical return: `OwnershipRight → REFUNDED`; revoke/expire grant và offline license của đúng source sau cùng transaction/outbox; không xóa ledger/provenance.
- Partial refund chỉ loại capability/source/line đã refund; không tác động owned core khác hoặc source độc lập.
- Seller-fault/recall áp dụng compensation matrix của OE-ODG-019; safe digital subset chỉ giữ khi Product/Safety matrix cho phép.
- Goodwill credit không làm ownership thay đổi và phải dùng adjustment type riêng, không ghi giả thành refund.
- Không commit entitlement effect từ client redirect; chỉ verified commerce reconciliation event có quyền tạo adjustment.

#### OE-ODG-018 — Chargeback/fraud và appeal

**Bản chốt đề xuất**

- Chargeback signal tạo case và freeze transfer/refund mới/new offline license của source bị ảnh hưởng; không delete OwnershipRight hoặc ledger.
- Khi provider xác nhận chargeback, affected source chuyển `SUSPENDED_PAYMENT_REVIEW`; người dùng có 30 ngày gửi appeal/evidence.
- Hết appeal hoặc có independent verified decision: affected paid source có thể chuyển `REVOKED_PAYMENT`; physical title không được hệ thống tuyên bố chuyển sang người khác.
- Provider reversal/merchant win phải reinstate idempotently và phát hành version mới cho resolver/license refresh.
- Permanent action cần Finance/Risk approver độc lập; Support/Agent không được quyết định.

### B. Ownership creation, organization scope và account deletion

#### OE-ODG-001 — Thời điểm tạo digital owned core

**Bản chốt đề xuất: hybrid theo channel/product type**

- D2C account-bound, không phải gift: verified payment tạo `OwnershipRight/PENDING`; verified fulfillment tạo `ACTIVE`. Pack activation chỉ bind PackInstance/provenance và trả lại right hiện có, không tạo owner khác.
- D2C marked-gift, anonymous retail hoặc reseller: purchase không tạo recipient ownership; private activation thành công mới atomically tạo `ACTIVE` cho recipient adult PersonAccount.
- Digital-only product: verified fulfillment tạo `ACTIVE`; không chờ physical activation.
- Subscription không tạo OwnershipRight.
- Duplicate trusted sources phải reconcile vào một business-unique right; client redirect/public identifier không tạo quyền.

#### OE-ODG-002 — B2B/school exception

**Bản chốt đề xuất:** Không có organization ownership exception trong consumer v1.

- School/B2B dùng `OrganizationLicense` và `Seat/MemberAccessGrant` riêng, không gắn OwnershipRight vào Household hoặc custodian cá nhân.
- Consumer PersonAccount có thể là purchaser/contact nhưng không biến thành owner của organization inventory.
- Migration tương lai phải versioned, explicit và reversible; không silently convert consumer OwnershipRight.
- `SCHOOL_LICENSE` không được giữ trong generic consumer Entitlement contract sau khi domain split.

#### OD-042 — Account deletion và ownership

**Bản chốt đề xuất**

- Không block quyền yêu cầu xóa chỉ vì còn ownership; trước confirmation phải trình bày ba lựa chọn: transfer cho adult đã xác minh, relinquish quyền, hoặc deactivation tạm thời.
- Transfer cần recipient acceptance và tuân OD-015/OE-ODG-014. Co-admin/Household không tự nhận ownership.
- Deletion/relinquish có cooling-off 14 ngày; trong thời gian này account bị deactivate, mutation bị chặn và có thể cancel bằng recent-auth/recovery hợp lệ.
- Sau cooling-off: revoke session/grant/license; unlink/delete ChildProfile và household history theo privacy workflow; pseudonymize owner reference trong ledger tối thiểu cần giữ; không chuyển child history cho recipient.
- Accounting/consumer dispute/legal-hold record được giữ riêng theo purpose và retention schedule; không dùng ledger retained để tiếp tục marketing/profile.

### C. Activation credential, abuse và recent authentication

#### OE-ODG-004 — PackActivationCredential lifecycle

**Bản chốt đề xuất**

- States: `ISSUED → ACTIVE → CONSUMED`; terminal alternatives `REVOKED`, `EXPIRED`, `REPLACED`.
- Không routine-expire credential chưa claim khi pack/edition vẫn được hỗ trợ. Expiry chỉ khi pack/edition hết support đã công bố, credential batch bị retire hoặc căn cứ safety/legal yêu cầu.
- Recall/revoke fail closed cho activation; secret đã consumed không được phát hành lại.
- Replacement yêu cầu verified pack/support evidence; transaction tạo credential mới và chuyển credential cũ sang `REPLACED/REVOKED` atomically.
- Server chỉ lưu digest/HMAC + key version; không log, echo hoặc nhận raw secret trong support attachment.

#### OE-ODG-005 — Rate limiting và risk action

**Bản chốt đề xuất cho pilot**

- Throttle theo authenticated PersonAccount, device, network risk bucket và HMAC prefix; không dựa một mình vào raw code hoặc IP.
- Sau mỗi failure áp dụng progressive delay và trả generic `retry_after` mà không công bố threshold/risk detail.
- Từ 10 failure/24 giờ trên account/device: bắt buộc fresh step-up trước attempt tiếp theo.
- Từ 20 failure/24 giờ hoặc distributed abuse signal: activation-only hold tối đa 24 giờ và mở risk review; không khóa login/owned content.
- Không permanent-lock unclaimed credential chỉ từ unauthenticated remote failures; không để attacker gây denial cho người mua hợp lệ.
- Successful verified claim đóng intent nhưng không xóa security evidence trước retention limit.

Các ngưỡng là policy versioned server-side và phải được pilot telemetry hiệu chỉnh; client không chứa số hoặc logic quyết định.

#### OE-ODG-010 — Recent-auth purpose và TTL

**Bản chốt đề xuất**

- Dùng entitlement-specific purposes trên Identity step-up contract, không dùng generic “owner transfer”.
- `PACK_ACTIVATE`, `HOUSEHOLD_GRANT_CREATE`, `HOUSEHOLD_GRANT_CHANGE`, `HOUSEHOLD_GRANT_REVOKE`: auth age tối đa 15 phút.
- Ownership transfer, account deletion/relinquish và support ownership adjustment: auth age tối đa 5 phút theo các quyết định liên quan.
- Risk event, new/untrusted device, vừa recovery, session/authorization version change hoặc security signal luôn yêu cầu step-up mới bất kể TTL còn lại.
- Intent bind actor + action + resource + expected version + nonce, dùng một lần; backend kiểm tra `auth_time`, client timer chỉ để UX và không cấp quyền.

#### OE-ODG-011 — Authoritative claim-state owner

**Bản chốt đề xuất**

- `MOD-PHYSICAL` authoritative cho manufacture, batch/edition, sale/fulfillment provenance, recall và retirement.
- `MOD-ENT` authoritative cho PackActivationCredential, claim eligibility projection, claim transaction và consumed/claimed outcome.
- Physical PackInstance không có một writable claim-state thứ hai; chỉ lưu/reference immutable `claim_outcome_id` hoặc consume versioned `PackClaimStateChanged` projection.
- Activation transaction, ownership, credential, ledger, audit/outbox nằm trong một MOD-ENT transaction boundary; physical/safety facts được đọc theo immutable version và rechecked trước commit.
- Mọi cross-module update sau commit là idempotent event consumer; không dùng distributed dual-write.

### D. Household, device và concurrent play

#### OE-ODG-008 — Co-admin authority

**Bản chốt đề xuất**

- Co-admin được xem masked ownership/access projection và tạo grant-change proposal.
- Chỉ owner PersonAccount của OwnershipRight được confirm create/change/revoke HouseholdAccessGrant bằng recent-auth.
- Co-admin không được đổi target Household, grant ownership-impacting scope hoặc tự approve proposal của mình.
- Co-admin vẫn có thể revoke thiết bị/session của chính mình và thực hiện Household command đã được Identity baseline cho phép; các quyền đó không chứng minh ownership.

#### OE-ODG-012 — Licensed-device limit

**Bản chốt đề xuất cho consumer v1**

- Tối đa 5 `ACTIVE` offline-licensed devices cho mỗi OwnershipRight/source, tính trên toàn HouseholdAccessGrant.
- Device phải `TRUSTED`, đúng Household/member scope và có authorization/revocation version hiện hành.
- Online login/trusted-device quota là IAM concern riêng và không tự tiêu thụ offline-license slot.
- Owner có thể revoke slot bằng recent-auth; thiết bị mới chỉ nhận license sau khi server thấy slot được giải phóng hoặc replacement workflow hoàn tất.
- Risk có thể giảm TTL/deny license mới nhưng không tăng quota hoặc tạo ownership.

#### OE-ODG-013 — Concurrent play

**Bản chốt đề xuất:** Không áp dụng concurrent-play cap cho owned core trong một active Household ở consumer v1.

- Resolver vẫn enforce đúng ownership/grant/member/ChildProfile/device/source scope.
- Anti-sharing dựa trên một active HouseholdAccessGrant, tối đa 5 offline devices, signed license và abuse telemetry; không khóa trẻ giữa phiên vì một account/device khác đang dùng.
- Subscription có thể có plan-specific concurrency sau này, nhưng phải công khai và không làm mất owned core.
- School/B2B concurrency thuộc OrganizationLicense, không tái dùng consumer rule.

### E. Transfer và gift

#### OD-015 — Transfer flow và proof

**Bản chốt đề xuất**

- Pack chưa claim: gift/private activation flow; không tạo transfer workflow giả.
- Pack đã claim: current owner step-up, nhập/chọn adult recipient, recipient nhận opaque offer và recent-auth acceptance trong 7 ngày.
- Sau acceptance có cooling-off 48 giờ; current owner có thể cancel; completion recheck mọi version/blocker rồi atomically chuyển owner và revoke/replace grant/offline license cũ.
- Standard proof là ownership/activation/order ledger gắn PackInstance; Public Card ID, ảnh chụp secret, device possession hoặc Household role không là proof.
- Support-assisted transfer chỉ khi self-service không khả dụng, cần hai proof category và dual approval; không lộ ChildProfile/history/Household của bên kia.

#### OE-ODG-014 — Transfer count và conflicts

**Bản chốt đề xuất**

- Tối đa 1 self-service transfer trên mỗi OwnershipRight trong rolling 90 ngày; không đặt lifetime maximum.
- Transfer tiếp theo trong cửa sổ cần support case, risk review và dual approval.
- Block request/accept/complete khi có refund, chargeback, claim dispute, recall, legal hold, pending deletion hoặc transfer khác.
- Conflict phát hiện trước completion đưa transfer về `CANCELLED/EXPIRED/REJECTED` phù hợp, không để OwnershipRight/PackInstance kẹt `TRANSFER_PENDING`.
- Completed transfer không được rollback bằng update đè; reversal là support adjustment mới có ledger và approval.

#### OE-ODG-015 — Gift expiry và revoke

**Bản chốt đề xuất**

- Gift invitation/recipient-binding token hết hạn sau 30 ngày; purchaser có thể reissue cho cùng hoặc recipient khác trước claim.
- Purchaser có thể revoke/cancel/reassign trước atomic claim; sau claim không còn quyền xem/revoke recipient ownership.
- Underlying physical activation credential không hết hạn theo invitation nếu pack còn supported; invitation và credential là hai artefact khác nhau.
- Recipient phải adult PersonAccount, recent-auth và explicit accept; ChildProfile không claim.
- Purchaser chỉ thấy `UNCLAIMED/OFFERED/CLAIMED/EXPIRED/REVOKED` generic; không thấy recipient Household, child, device hoặc entitlement.

### F. Offline, recall, privacy và support

#### OD-016 — Offline TTL và revoke propagation

**Bản chốt đề xuất cho pilot**

| Source/scope | Max offline TTL | Additional cap |
|---|---:|---|
| Owner sử dụng owned core | 30 ngày | Không vượt product/support/safety effective window |
| HouseholdAccessGrant member | 14 ngày | Không vượt membership/grant expiry |
| Subscription source | 7 ngày | Không vượt paid/grace effective end |
| Temporary access | 72 giờ | Không vượt temporary membership expiry |
| Safety-sensitive/recalled capability | Online-only hoặc TTL ngắn hơn theo signed Safety policy | Exact scoped deny; không block source/capability khác |

- License có issuer, audience/device, subject/scope, issued-at, not-before, expiry, policy/auth/revocation/source versions và unique lineage ID; signature fail closed.
- Revoke có hiệu lực online ngay khi resolver/revalidation thấy version mới. Thiết bị đang offline chỉ bị chặn khi nhận signed revocation/min-safe version hoặc license tự hết hạn; không thông báo “đã thu hồi trên mọi thiết bị” trước thời điểm đó.
- Hết hạn không xóa downloaded pack/checksum; chỉ chặn mở phiên mới. Phiên đang chạy được đi tới điểm dừng an toàn, trừ exact Safety policy yêu cầu chặn ngay.

#### OE-ODG-006 — Retention

**Bản chốt đề xuất**

| Data class | Retention proposal | Disposition |
|---|---:|---|
| Accounting/order/refund evidence và ledger cần cho chứng từ | 10 năm sau kỳ/terminal event khi thuộc nghĩa vụ kế toán | Pseudonymize direct identifiers; restrict purpose/access; legal hold overrides deletion only trong exact scope |
| OwnershipRight/provenance không thuộc chứng từ | Trong thời gian active + 24 tháng sau terminal | Giữ opaque lineage/reason; xóa direct profile fields |
| Credential digest/state/key version | Tới terminal + 24 tháng | Crypto-erase key material khi hết căn cứ; giữ non-secret aggregate nếu cần fraud metric |
| Failed activation attempt/security evidence | 90 ngày | Aggregate/pseudonymize; không raw secret/IP lâu hơn nhu cầu investigation |
| Dispute attachment/evidence | 180 ngày sau case close | Secure delete; case outcome/reason/audit tối thiểu theo schedule riêng |
| ChildProfile/play/learning history | Theo privacy/child module, không theo ownership ledger | Không transfer và không dùng làm proof ownership |

Mọi thời hạn phải xuất hiện trong public privacy/consumer-information rule phù hợp, có purpose/legal-basis mapping và DSR exception log. Legal có quyền thay đổi con số trước approval nếu phân loại chứng từ thực tế khác.

#### OE-ODG-007 — Claim dispute proof và review

**Bản chốt đề xuất**

- Requester phải authenticated/recent-auth và cung cấp ít nhất hai category độc lập: verified order/payment reference; retail receipt; pack serial + possession challenge ảnh mới; activation/ownership ledger fact đã có trong hệ thống.
- Không chấp nhận Public Card ID, raw activation secret trong attachment, IP/GPS/device name hoặc ảnh chụp cũ làm proof duy nhất.
- Support chỉ triage và xem masked projection; Risk/Entitlement reviewer khác actor quyết định; ownership-changing outcome cần dual approval theo OE-ODG-020.
- Requester và current claimant không bao giờ thấy identity, Household, order, device hoặc exact activity của nhau.
- Attachment evidence giữ 180 ngày sau close rồi secure-delete, trừ legal hold; outcome ledger chỉ giữ opaque reason/provenance.

#### OE-ODG-019 — Recall compensation

**Bản chốt đề xuất: case-by-severity**

- Safety authority có quyền exact-scope block activation/runtime trước compensation decision.
- Defect ảnh hưởng an toàn: stop supply/activation, notify theo approved recall, replacement ưu tiên; refund khi replacement không có/không phù hợp hoặc quy định áp dụng yêu cầu.
- Defect không ảnh hưởng an toàn nhưng làm sai cam kết: repair/replacement/refund theo approved commerce matrix.
- Safe digital subset tiếp tục chỉ khi Safety Owner ký xác nhận không bị ảnh hưởng; không dùng retained access để phủ nhận quyền compensation.
- Ownership/provenance không bị xóa; compensation là record riêng, idempotent và không được Support/Agent tự hứa.

#### OE-ODG-020 — Support adjustment và SoD

**Bản chốt đề xuất**

- R-SUPPORT chỉ `VIEW_MASKED`, `CREATE_PROPOSAL`, `REQUEST_EVIDENCE`, `COMMUNICATE_OUTCOME`; không direct grant/revoke/transfer/refund/claim correction.
- Allowlisted workflow service là actor duy nhất apply approved domain adjustment.
- Independent dual approval bắt buộc cho: đổi owner/claimant, transfer reversal, ownership/grant revoke, refund/chargeback permanent effect, recall exception và deletion/legal-hold override.
- Low-risk reversible actions như resend notification, refresh status hoặc update non-sensitive case metadata có thể single-actor theo allowlist.
- Cùng actor không vừa propose vừa approve; reviewer không thuộc cùng active case role; Agent luôn denied; break-glass không grant ownership, bypass signature/RLS hoặc self-approve.
- Mọi action có expected version, reason category, before/after allowlist, case/evidence reference, expiry, correlation và immutable audit.

## 4. Cross-decision consistency checks

| Dependency | Chốt nhất quán |
|---|---|
| OD-012 ↔ OE-ODG-017 ↔ OE-ODG-018 | Refund là verified adjustment; chargeback là review/suspension path; cả hai không delete ledger hoặc silently change unrelated source |
| OD-015 ↔ OE-ODG-014 ↔ OD-042 | Transfer dùng cùng recipient acceptance, 48-hour cooling-off và blocker set; deletion không tạo transfer ngầm |
| OD-016 ↔ OE-ODG-012 ↔ OE-ODG-013 | Offline abuse được kiểm soát bằng TTL + 5 device slots; không thêm concurrent-play cap cho owned core |
| OE-ODG-001 ↔ OE-ODG-011 | Trusted trigger khác nhau theo channel nhưng MOD-ENT là một authoritative claim/ownership transaction owner |
| OE-ODG-004 ↔ OE-ODG-005 ↔ OE-ODG-010 | Credential one-time/revocable; throttling không tạo account DoS; recent-auth bind exact intent |
| OE-ODG-006 ↔ OE-ODG-007 ↔ OD-042 | DSR xóa/unlink personal/child data; chỉ giữ tối thiểu pseudonymous ledger/evidence trong purpose/retention hợp lệ |
| OE-ODG-008 ↔ OE-ODG-020 | Co-admin/Support có thể propose nhưng không self-approve ownership-impacting mutation |
| OE-ODG-019 ↔ approved OE-ODG-009 | Safety deny chỉ override đúng scope; compensation không làm source khác biến mất |

## 5. Owner approval conditions

Trước khi đổi bất kỳ row nào sang `APPROVED`, đề nghị Owner ghi đủ:

1. `Decision ID` và nguyên văn phương án được chọn, gồm mọi con số đã sửa.
2. Effective date và product/channel/market scope.
3. Đồng chủ sở hữu bắt buộc đã review: Product, Legal/Privacy, Security/Risk, Commerce/Finance, Safety hoặc Architecture tùy row.
4. Migration/compatibility rule cho dữ liệu/quyền đã tồn tại.
5. Customer communication và exception/escalation owner.
6. Pilot metric và ngày review lại cho numeric threshold/TTL/quota.

Mẫu phản hồi:

```text
Decision ID:
Outcome: APPROVE | APPROVE WITH CHANGE | REJECT
Approved wording / requested change:
Effective scope/date:
Required co-signers:
Migration/exception notes:
Reviewer name and date:
```

## 6. Research basis

### Authoritative internal sources

- `AGENTS.md` non-negotiable constraints.
- `docs/requirements/02_ownership_entitlement/Ownership_Entitlement_FRS.md`.
- `docs/requirements/02_ownership_entitlement/Owner_Decision_Gaps.csv`.
- `docs/decisions/Owner_Decision_Gaps.csv` existing owner-review proposals.
- Identity & Household baseline 1.1 and purpose-bound recent-auth contracts.
- Ownership merge, security/privacy, state/API/event/data/permission matrices and independent remediation review.

### External sources checked

- [Luật Bảo vệ quyền lợi người tiêu dùng 19/2023/QH15](https://vanban.chinhphu.vn/?docid=208363&pageid=27160): consumer information, remote transactions, continuous services, defective-product recall/compensation and consumer-data protection; effective `2024-07-01`.
- [Nghị định 55/2024/NĐ-CP](https://vanban.chinhphu.vn/?docid=210254&pageid=27160): implementation detail for the Consumer Protection Law; effective `2024-07-01`.
- [Luật Bảo vệ dữ liệu cá nhân 91/2025/QH15](https://vanban.chinhphu.vn/?docid=214590&pageid=27160) and [Nghị định 356/2025/NĐ-CP](https://vanban.chinhphu.vn/?classid=1&docid=216387&pageid=27160): current privacy framework effective `2026-01-01`, including child-data and data-subject-right considerations.
- [Luật Kế toán 88/2015/QH13](https://vanban.chinhphu.vn/?classid=1&docid=183198&pageid=27160&typegroupid=3): basis for Legal/Finance classification of records that may require long retention; not every entitlement record is automatically an accounting record.
- [NIST SP 800-63B-4](https://pages.nist.gov/800-63-4/sp800-63b.html): purpose/risk-sensitive reauthentication, rate limiting, one-time/hashed secrets and authenticator lifecycle.
- [NIST SP 800-53 Rev. 5.1, AC-5/AC-6](https://csrc.nist.gov/CSRC/media/Projects/risk-management/800-53%20Downloads/800-53r5/SP_800-53_v5_1-derived-OSCAL.pdf): separation of duties and least privilege.
- [RFC 8392 — CBOR Web Token](https://www.rfc-editor.org/info/rfc8392/): signed offline token claims including audience and expiration.
- [OWASP Transaction Authorization](https://cheatsheetseries.owasp.org/cheatsheets/Transaction_Authorization_Cheat_Sheet.html), [Authorization](https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html), [Business Logic Security](https://cheatsheetseries.owasp.org/cheatsheets/Business_Logic_Security_Cheat_Sheet.html) and [Secrets Management](https://cheatsheetseries.owasp.org/cheatsheets/Secrets_Management_Cheat_Sheet.html): server-side enforcement, deny-by-default, intent binding, state validation, SoD and secret non-disclosure.

## 7. Independent recommendation statement

Khuyến nghị chuyên môn là Owner review theo **một gói**, không duyệt rời từng con số nếu dependency chưa được kiểm tra. Bốn nội dung cần Legal/Privacy co-sign bắt buộc trước approval là `OD-012`, `OD-042`, `OE-ODG-006` và `OE-ODG-019`; các quyết định transfer/refund/chargeback cũng cần Legal review vì tác động tài sản và consumer promise. Tài liệu này không tự đóng decision và không cho phép production implementation.
