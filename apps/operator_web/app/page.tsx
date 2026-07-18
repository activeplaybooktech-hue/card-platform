import { ApPageShell, ApStateBadge, ApTrustNotice } from "@active-playbook/ui-web";
import Link from "next/link";

const fixtures = [
  { label: "API mode", value: "Local probes only" },
  { label: "Data source", value: "Synthetic fixture" },
  { label: "Baseline", value: "Not requested" }
] as const;

export default function OperatorHome() {
  return (
    <ApPageShell eyebrow="Development shell" title="Operator console foundation">
      <div style={{ display: "grid", gap: "2rem" }}>
        <ApTrustNotice>
          Không có đăng nhập, dữ liệu production hoặc command nghiệp vụ trong shell này.
        </ApTrustNotice>
        <section aria-labelledby="technical-state">
          <h2 id="technical-state">Trạng thái kỹ thuật</h2>
          <div
            style={{
              display: "grid",
              gridTemplateColumns: "repeat(auto-fit, minmax(14rem, 1fr))",
              gap: "1rem"
            }}
          >
            {fixtures.map((fixture) => (
              <article key={fixture.label} className="ap-state-panel">
                <p>{fixture.label}</p>
                <ApStateBadge>{fixture.value}</ApStateBadge>
              </article>
            ))}
          </div>
        </section>
        <nav
          aria-label="Development links"
          style={{ display: "flex", gap: "1rem", flexWrap: "wrap" }}
        >
          <Link href="/mock-login">Mock login placeholder</Link>
          <a href="http://127.0.0.1:6006">Component gallery</a>
        </nav>
      </div>
    </ApPageShell>
  );
}
