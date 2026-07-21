import { ApPageShell, ApStateBadge, ApTrustNotice } from "@active-playbook/ui-web";

export default function PublicHome() {
  return (
    <ApPageShell eyebrow="Provisional technical shell" title="Public web foundation">
      <div style={{ display: "grid", gap: "2rem", maxWidth: "48rem" }}>
        <p>
          Trang này xác nhận nền tảng render dùng chung đã hoạt động. Nội dung sản phẩm sẽ chỉ xuất
          hiện trong một task được duyệt riêng.
        </p>
        <ApTrustNotice>
          Không có giá, checkout, claim sản phẩm, tài khoản hoặc kết nối production.
        </ApTrustNotice>
        <div>
          <ApStateBadge>Technical evidence only</ApStateBadge>
        </div>
      </div>
    </ApPageShell>
  );
}
