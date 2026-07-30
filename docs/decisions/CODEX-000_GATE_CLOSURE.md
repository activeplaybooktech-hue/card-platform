# CODEX-000 Gate Closure Record

Date: 2026-07-18
Scope: repository bootstrap and local development foundation only
Authority boundary: Codex may verify technical evidence but may not invent product identifiers, approve visual evidence, accept legal terms for an organization, or create a human reviewer identity.

## Gate status

| Gate | Closure condition | Evidence | Status |
| --- | --- | --- | --- |
| Toolchain and workstation | Required tools installed; doctor passes with Docker running | `PREREQUISITES.md`; `pnpm run doctor`; `pnpm bootstrap` | `CLOSED_TECHNICAL` |
| Repository quality | Format, lint, typecheck, tests, contracts, builds and security scans pass | `CODEX-000_REPORT.md` | `CLOSED_TECHNICAL` |
| Flutter build smoke | Platform-neutral bundle and native configuration checks pass | `pnpm build`; `pnpm mobile:check:native` | `CLOSED_TECHNICAL` |
| Local infrastructure | Supabase database/RLS, Temporal health and provider-free Terraform validate locally | `CODEX-000_REPORT.md` | `CLOSED_TECHNICAL` |
| Health/readiness | Local `/health` and `/ready` return HTTP 200 and propagate correlation IDs | `CODEX-000_REPORT.md` | `CLOSED_TECHNICAL` |
| Architecture decisions | CODEX-000 ADR-002 through ADR-011 are accepted from the owner-approved bootstrap plan | `docs/adr/ADR-002-monorepo-strategy.md` through `docs/adr/ADR-011-observability-baseline.md` | `CLOSED_AUTHORITY_CONFIRMED` |
| Native mobile identifiers | Exact Android application ID, iOS bundle ID, display name and organization identifier are owner-directed | `com.activeplaybook.family`; `Active Playbook`; implementation continuation on 2026-07-17 | `CLOSED_OWNER_DIRECTION` |
| Android native package | Approved identifier exists, Android runner is generated, and debug APK build passes | `pnpm mobile:build:android-debug`; `aapt`; `apksigner`; APK SHA-256 recorded in `CODEX-000_REPORT.md` | `CLOSED_TECHNICAL` |
| iOS native package | Approved identifier exists and package build passes on macOS/Xcode | Windows runner/config check passes; GitHub Actions run `29638774076`, job `88065594062`, built iOS debug with `--no-codesign` successfully on `macos-15` at commit `494af540709b2907538c47d2c43c597ce93536d4` | `CLOSED_REMOTE_MACOS_CI` |
| Mobile typography | Owner approves system fallback for CODEX-000 or provides a legally reviewed mobile font source | Historical fallback approved on 2026-07-18; superseded for the active mobile baseline on 2026-07-24 by the pinned OFL-1.1 Be Vietnam Pro variable TTF | `CLOSED_OWNER_DIRECTION_SUPERSEDED_BY_ASSET` |
| Public Web shell authority | Owner either classifies the shell as non-canonical technical evidence or supplies a canonical Screen/Use Case/Business Rule mapping | Owner direction on 2026-07-18; the provisional shell remains technical/non-canonical and its CODEX-000 Feature/Use Case/Business Rule mappings are `NOT_APPLICABLE_FOR_CODEX_000` | `CLOSED_OWNER_DIRECTION` |
| Human visual review | Required only before creating or replacing a visual-regression baseline | Owner direction states CODEX-000 uses the 36 renders as technical evidence only; manifests record `NOT_REQUESTED` and no approved baseline files | `NOT_APPLICABLE_FOR_CODEX_000` |
| Docker Desktop license | Organization confirms eligibility for Docker Personal or records a paid entitlement | Eligibility depends on organization size, revenue, government status and use | `OWNER_LEGAL_INPUT_REQUIRED` |
| Terraform BUSL-1.1 | Owner/Legal confirms use is internal/non-competitive or obtains other terms | Current repository use is internal bootstrap and does not host/embed a Terraform-competing offering | `OWNER_LEGAL_ACKNOWLEDGEMENT_REQUIRED` |
| Remote CI | A separate non-production remote context is approved and all required jobs pass | Owner authorized the CODEX bootstrap branch push to `https://github.com/activeplaybooktech-hue/card-platform.git` on 2026-07-18; run `29639596650` passed TypeScript/Web, Flutter/Android, iOS macOS and secret-scan jobs at implementation commit `691261d7d014dd1fd6a0dd7834f678f3cf8ac2b2`; CI has no deployment step | `CLOSED_TECHNICAL` |

## Recommended owner decisions

The following legal facts are still required from the Owner or authorized organization representative. They cannot be inferred from technical execution.

1. Docker Desktop: confirm one of the following facts: personal use; small business below both published thresholds; qualifying education/non-commercial open-source use; paid subscription; or government/larger-enterprise use requiring paid entitlement.
2. Terraform: confirm that Terraform is used only as an internal infrastructure tool and is not hosted or embedded in a paid offering that competes with HashiCorp Terraform.

Official license-screening sources:

- Docker Desktop Windows installation terms: <https://docs.docker.com/desktop/setup/install/windows-install/>.
- HashiCorp BUSL licensing clarification for internal and non-competitive use: <https://www.hashicorp.com/en/blog/hashicorp-updates-licensing-faq-based-on-community-questions>.
- Terraform source repository license declaration: <https://github.com/hashicorp/terraform>.

This record is a technical applicability screen, not legal advice or acceptance of terms on behalf of an organization.

## Technical visual evidence disposition

The deterministic renders remain embedded in:

- `docs/requirements/00_bootstrap/screens/CODEX-000_WEB_SHELLS.md`;
- `design/screens/bootstrap/O-001/`;
- `design/screens/bootstrap/O-002/`;
- `design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/`.

Owner direction states that manual review of these renders is not required for CODEX-000 because the design is already documented. The evidence covers `DEFAULT`, `READ_ONLY`, `REDUCED_MOTION` and `LARGE_TEXT` at `390x844`, `1280x800` and `1440x1024` for each screen.

Technical evidence verified on 2026-07-17: all 36 referenced PNGs exist at their declared dimensions, deterministic rendering passes, and every screen/state/viewport passes the automated no-horizontal-overflow assertion. These artifacts are not an approved visual-regression baseline. If a future task requests a baseline or golden replacement, the mandatory human approval gate applies at that time.

## Closed mobile identity

```text
Android applicationId: com.activeplaybook.family
iOS bundleIdentifier: com.activeplaybook.family
Application display name: Active Playbook
Organization/reverse-domain identifier: com.activeplaybook
```

Native release signing, store registration and production credentials are not authorized by this decision.

## Closed technical authority decisions

- Mobile typography: CODEX-000 originally kept `Be Vietnam Pro Variable` as
  the canonical token while using the platform fallback. Owner authorization
  on `2026-07-24` supersedes that runtime choice for the active mobile baseline;
  Flutter now uses the pinned official variable TTF recorded in
  `design/fonts/FONT_LICENSES.md`. No unreviewed binary is bundled.
- Public Web shell: `SCREEN-PUBLIC-WEB-SHELL` remains a provisional technical evidence identifier. It is not added to the canonical product screen catalogue, and all Feature/Use Case/Business Rule mappings are `NOT_APPLICABLE_FOR_CODEX_000`. A future product requirement must supply its own approved canonical mapping.

## Remaining Owner response template

```text
CODEX-000 GATE DECISIONS

Docker Desktop eligibility: PERSONAL | SMALL_BUSINESS_BELOW_BOTH_THRESHOLDS | EDUCATION_OR_NON_COMMERCIAL_OSS | PAID_SUBSCRIPTION | GOVERNMENT_OR_LARGE_ENTERPRISE
Terraform use: INTERNAL_NON_COMPETITIVE | OTHER_REQUIRES_LEGAL_REVIEW
```

No gate may be changed to `APPROVED` from an empty, inferred or AI-generated owner response.
