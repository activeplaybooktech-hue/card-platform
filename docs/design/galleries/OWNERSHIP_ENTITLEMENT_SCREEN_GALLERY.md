# Ownership & Entitlement — Visual Batch A Gallery

Status: **PENDING HUMAN VISUAL APPROVAL**. Đây là review candidates render từ Flutter harness, không phải approved regression baseline.

## Flow architecture

| Flow moment | Canonical screen | Visual composition | Delivered states |
|---|---|---|---|
| Activate Pack Intro | F-018 | Hành trình ba bước với minh họa bộ thẻ; CTA được đặt sau giải thích về mã riêng. | DEFAULT; OFFLINE; SESSION_EXPIRED; REDUCED_MOTION; LARGE_TEXT |
| Scan Private Secret; Public Card ID Scanned | F-019 | Camera portal tối, scan frame lớn, điều khiển đèn và fallback nhập tay; state Public ID dùng thẻ so sánh hai loại mã. | DEFAULT; ERROR_RECOVERABLE; OFFLINE; PERMISSION_REQUIRED; PERMISSION_DENIED; SESSION_EXPIRED; REDUCED_MOTION; LARGE_TEXT |
| Manual Secret Entry; Verifying; Invalid Secret | F-020 | Form-first cho nhập mã; verifying chuyển sang progress rail ba bước; lỗi dùng notice card có recovery cụ thể. | DEFAULT; LOADING; ERROR_RECOVERABLE; ERROR_BLOCKING; OFFLINE; SESSION_EXPIRED; REDUCED_MOTION; LARGE_TEXT |
| Claim Confirmation; Claiming; Pack Recalled | F-021 | Receipt-style confirmation và progress rail cho nhánh bình thường; safety notice coral riêng cho pack thu hồi. | DEFAULT; LOADING; ERROR_BLOCKING; SESSION_EXPIRED; CONFIRMATION; REDUCED_MOTION; LARGE_TEXT |
| Activation Success; Already Claimed by Self | F-022 | Receipt card hai dòng giải thích “đã ghi nhận trước đó” và “quyền dùng trong gia đình”; restrained delight, không pháo hoa. | SUCCESS; READ_ONLY; REDUCED_MOTION; LARGE_TEXT |
| Claimed by Other; Claim Dispute | F-023 | Privacy-support composition với claimant visual đã mask; intake card tối giản, progress và receipt không hứa kết quả. | DEFAULT; LOADING; ERROR_BLOCKING; SUCCESS; SESSION_EXPIRED; REDUCED_MOTION; LARGE_TEXT |
| Ownership Detail; Access Source Detail | F-025 | Provenance compass, ownership card, household access rail và source-specific stack; read-only view chuyển sang access-first và ẩn owner identity. | DEFAULT; LOADING; ERROR_RECOVERABLE; ERROR_BLOCKING; OFFLINE; SESSION_EXPIRED; READ_ONLY; REDUCED_MOTION; LARGE_TEXT |
| Ownership Center | F-045 | Dashboard có hai tab “Quyền sở hữu/Quyền sử dụng”, summary cards, source labels, skeleton, empty và error panels. | DEFAULT; LOADING; EMPTY; ERROR_RECOVERABLE; ERROR_BLOCKING; OFFLINE; PERMISSION_DENIED; SESSION_EXPIRED; READ_ONLY; REDUCED_MOTION; LARGE_TEXT |

## Visual evidence

### F-018 — Giới thiệu kích hoạt — DEFAULT

![F-018 DEFAULT](../../../design/screens/ownership-entitlement/F-018/F-018__DEFAULT__390x844__v1.png)

### F-018 — Giới thiệu kích hoạt — OFFLINE

![F-018 OFFLINE](../../../design/screens/ownership-entitlement/F-018/F-018__OFFLINE__390x844__v1.png)

### F-019 — Quét mã kích hoạt riêng — DEFAULT

![F-019 DEFAULT](../../../design/screens/ownership-entitlement/F-019/F-019__DEFAULT__390x844__v1.png)

### F-019 — Quét mã kích hoạt riêng — ERROR_RECOVERABLE

![F-019 ERROR_RECOVERABLE](../../../design/screens/ownership-entitlement/F-019/F-019__ERROR_RECOVERABLE__390x844__v1.png)

### F-020 — Nhập và xác minh mã riêng — DEFAULT

![F-020 DEFAULT](../../../design/screens/ownership-entitlement/F-020/F-020__DEFAULT__390x844__v1.png)

### F-020 — Nhập và xác minh mã riêng — LOADING

![F-020 LOADING](../../../design/screens/ownership-entitlement/F-020/F-020__LOADING__390x844__v1.png)

### F-021 — Xác nhận claim — DEFAULT

![F-021 DEFAULT](../../../design/screens/ownership-entitlement/F-021/F-021__DEFAULT__390x844__v1.png)

### F-021 — Xác nhận claim — LOADING

![F-021 LOADING](../../../design/screens/ownership-entitlement/F-021/F-021__LOADING__390x844__v1.png)

### F-022 — Kết quả kích hoạt — SUCCESS

![F-022 SUCCESS](../../../design/screens/ownership-entitlement/F-022/F-022__SUCCESS__390x844__v1.png)

### F-022 — Kết quả kích hoạt — READ_ONLY

![F-022 READ_ONLY](../../../design/screens/ownership-entitlement/F-022/F-022__READ_ONLY__390x844__v1.png)

### F-023 — Kích hoạt cần hỗ trợ — DEFAULT

![F-023 DEFAULT](../../../design/screens/ownership-entitlement/F-023/F-023__DEFAULT__390x844__v1.png)

### F-023 — Kích hoạt cần hỗ trợ — LOADING

![F-023 LOADING](../../../design/screens/ownership-entitlement/F-023/F-023__LOADING__390x844__v1.png)

### F-025 — Chi tiết quyền và nguồn truy cập — DEFAULT

![F-025 DEFAULT](../../../design/screens/ownership-entitlement/F-025/F-025__DEFAULT__390x844__v1.png)

### F-025 — Chi tiết quyền và nguồn truy cập — LOADING

![F-025 LOADING](../../../design/screens/ownership-entitlement/F-025/F-025__LOADING__390x844__v1.png)

### F-045 — Trung tâm quyền của bạn — DEFAULT

![F-045 DEFAULT](../../../design/screens/ownership-entitlement/F-045/F-045__DEFAULT__390x844__v1.png)

### F-045 — Trung tâm quyền của bạn — LOADING

![F-045 LOADING](../../../design/screens/ownership-entitlement/F-045/F-045__LOADING__390x844__v1.png)

## Render contract

- Source: `prototypes/ownership-entitlement/lib/main.dart`.
- Method: `FLUTTER_GOLDEN`; deterministic fixture; không network/production data/secret.
- Viewports: 390x844, 360x800, 430x932, 1024x1366.
- Canonical logo: `design/brand/active-playbook-mark.png` trên nền trắng/sáng.
- 236 PNG review candidates; mọi state P0 áp dụng có đủ bốn viewport.
- Static HTML đã được loại khỏi deliverable theo yêu cầu trực tiếp của task.
