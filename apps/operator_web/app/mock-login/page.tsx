import { ApButton, ApPageShell, ApTextField, ApTrustNotice } from "@active-playbook/ui-web";

export default function MockLoginPage() {
  return (
    <ApPageShell eyebrow="SYNTHETIC_NON_PRODUCTION" title="Mock login placeholder">
      <div style={{ display: "grid", gap: "1.5rem", maxWidth: "32rem" }}>
        <ApTrustNotice>Form này không gửi dữ liệu và không xác thực tài khoản.</ApTrustNotice>
        <ApTextField label="Email minh hoạ" disabled placeholder="operator@example.invalid" />
        <ApButton disabled>Đăng nhập bị vô hiệu hoá</ApButton>
      </div>
    </ApPageShell>
  );
}
