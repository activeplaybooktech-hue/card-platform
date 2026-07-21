# CODEX-000 Web Shell Screen Requirements

Status: `IMPLEMENTED_SOURCE / TECHNICAL_EVIDENCE_ONLY`
Scope: technical shell only; this document does not approve production authentication, dashboard behavior, commerce, public claims, or a new business feature.
Canonical sources: `ux/Screen_Spec_Catalogue.csv`, CODEX-000 approved brief, Calm Wonder design standard, canonical tokens, and ODG-009.
Fixture policy: `SYNTHETIC_NON_PRODUCTION`; no production reads or writes.

## O-001 — Operator Sign-in Mock

- Screen ID / authority: `O-001` / `CANONICAL_APPROVED` by ODG-009. The implementation is only a non-functional CODEX-000 placeholder for the canonical screen.
- Purpose: prove Trust Layer layout, disabled form behavior, responsive rendering, and component reuse without implementing authentication.
- Actor: developer or operator reviewer using the local shell; no authenticated identity is created.
- Entry: direct local route `/mock-login` from O-002 or browser navigation.
- Exit: browser back/navigation only; the disabled action cannot create a session.
- Primary CTA: `Đăng nhập bị vô hiệu hoá`, always disabled.
- Secondary actions: none.
- Backend authorization: no backend request. Production O-001 remains subject to SSO/passkey/MFA, role loading, deny-by-default authorization, and audit from the canonical catalogue; those behaviors are outside CODEX-000.
- Data read/write: none. The example address uses the reserved `.invalid` domain.
- Feature / Use Case / Business Rule mapping: `NOT_APPLICABLE_FOR_CODEX_000`. This implementation is a technical placeholder and does not claim the canonical product behavior; CODEX-000 additionally enforces no consumer account, no production secret, no network call, and no implied successful login.
- Error mapping: not applicable because no command is available; product errors such as `ROLE_DENIED` are deliberately not simulated as implemented behavior.
- Telemetry: none from this placeholder.
- Responsive rules: one column; 20 px mobile margin; maximum form width 32 rem; no horizontal scrolling at 390×844, 1280×800 or 1440×1024.
- Component inventory: `ApPageShell`, `ApTrustNotice`, `ApTextField`, `ApButton`.
- Prototype/source: `apps/operator_web/app/mock-login/page.tsx`.
- Render method/output: Playwright from the Next.js source; deterministic PNGs under `design/screens/bootstrap/O-001/`.
- Accessibility checks: labelled disabled input, disabled button semantics, visible focus rules for future enabled controls, 200% text reflow, reduced-motion CSS.
- Visual review plan: CODEX-000 keeps deterministic renders as technical evidence only. If a future task requests a visual-regression baseline, a human must first check hierarchy, disabled affordance, Vietnamese copy, no invented logo/claim, and Trust Layer calmness at 390×844, 1280×800 and 1440×1024.

### O-001 State Matrix

| State | Applicability | Reason / source status |
|---|---|---|
| DEFAULT | APPLICABLE | Runnable mock route; source ready for deterministic render. |
| LOADING | NOT APPLICABLE | No request or async authentication exists in CODEX-000. |
| EMPTY | NOT APPLICABLE | The placeholder has no collection. |
| SUCCESS | NOT APPLICABLE | A mock must not imply successful authentication. |
| ERROR_RECOVERABLE | NOT APPLICABLE | No command is sent. |
| ERROR_BLOCKING | NOT APPLICABLE | Production auth blocking states remain a later approved task. |
| OFFLINE | NOT APPLICABLE | The placeholder is static and performs no network request. |
| PERMISSION_REQUIRED | NOT APPLICABLE | No permission is requested. |
| PERMISSION_DENIED | NOT APPLICABLE | Canonical role denial is not implemented by this mock. |
| SESSION_EXPIRED | NOT APPLICABLE | No session exists. |
| READ_ONLY | APPLICABLE | Disabled field and action explicitly communicate no-op behavior. |
| CONFIRMATION | NOT APPLICABLE | No mutation occurs. |
| DESTRUCTIVE_CONFIRMATION | NOT APPLICABLE | No destructive action exists. |
| REDUCED_MOTION | APPLICABLE | Global reduced-motion media rule disables non-essential transitions. |
| LARGE_TEXT | APPLICABLE | Fluid typography and one-column form reflow without truncation. |

### O-001 Emotional and Trust Design

- Desired emotional state: calm certainty that this is a local, non-functional shell.
- Primary perceived risk: confusing a mock for real authentication or entering real credentials.
- Trust evidence: explicit synthetic notice, disabled fields/actions, `.invalid` example domain.
- Cognitive load budget: one notice, one field, one disabled action.
- Autonomy: the user may leave without any mutation.
- Competence: copy explains exactly what cannot happen.
- Relatedness: neutral Vietnamese copy without blame.
- Delight moment: not applicable on the Trust Layer.
- Ethical conversion: no urgency, upsell, claim, or dark pattern.
- Child safety: no child account, profile, media, or data.
- Exit feeling: the reviewer knows auth is intentionally absent.

## O-002 — Operations Dashboard Shell

- Screen ID / authority: `O-002` / `CANONICAL_APPROVED` by ODG-009. The implementation is a technical dashboard placeholder, not the production dashboard.
- Purpose: prove the Operator Console runtime, Refine/TanStack provider shell, shared Trust Layer components, and development links.
- Actor: local developer or operator reviewer; no role or authorization is inferred.
- Entry: local root `/`.
- Exit: mock O-001 or separate local Storybook URL.
- Primary CTA: none; all cards are informational.
- Secondary actions: local mock-login link and local component-gallery link.
- Backend authorization: no backend request; production widgets remain role-scoped and deny-by-default.
- Data read/write: three immutable synthetic technical labels; no queue, SLA, incident, release, cost, or child PII.
- Feature / Use Case / Business Rule mapping: `NOT_APPLICABLE_FOR_CODEX_000`. This implementation is a technical placeholder and does not claim the canonical product dashboard behavior; CODEX-000 enforces synthetic-only data and no business commands.
- Error mapping: not applicable to static fixtures; `DATA_DELAY` and production degradation semantics are not implemented.
- Telemetry: none from the shell.
- Responsive rules: technical cards auto-fit at a minimum 14 rem; local links wrap; page width is capped at 72 rem.
- Component inventory: `ApPageShell`, `ApTrustNotice`, `ApStateBadge`, native semantic sections and links.
- Prototype/source: `apps/operator_web/app/page.tsx` with `apps/operator_web/app/providers.tsx`.
- Render method/output: Playwright from the Next.js source; deterministic PNGs under `design/screens/bootstrap/O-002/`.
- Accessibility checks: ordered heading structure, labelled nav, semantic articles, keyboard links, 200% text reflow, reduced motion.
- Visual review plan: no baseline is requested by CODEX-000. A future baseline task must obtain human review at 390×844, 1280×800 and 1440×1024 for role-neutral language, visible local boundary, no child PII, no invented operational metrics, and Trust Layer hierarchy.

### O-002 State Matrix

| State | Applicability | Reason / source status |
|---|---|---|
| DEFAULT | APPLICABLE | Runnable static dashboard shell. |
| LOADING | NOT APPLICABLE | No query is issued. |
| EMPTY | NOT APPLICABLE | Fixed technical labels are always present. |
| SUCCESS | NOT APPLICABLE | The shell does not represent completion of a business operation. |
| ERROR_RECOVERABLE | NOT APPLICABLE | No remote dependency is called. |
| ERROR_BLOCKING | NOT APPLICABLE | No business flow can be blocked. |
| OFFLINE | NOT APPLICABLE | The route is static after local build. |
| PERMISSION_REQUIRED | NOT APPLICABLE | No permission is requested. |
| PERMISSION_DENIED | NOT APPLICABLE | No role is loaded or inferred. |
| SESSION_EXPIRED | NOT APPLICABLE | No session exists. |
| READ_ONLY | APPLICABLE | Every technical card is informational and immutable. |
| CONFIRMATION | NOT APPLICABLE | No mutation occurs. |
| DESTRUCTIVE_CONFIRMATION | NOT APPLICABLE | No destructive action exists. |
| REDUCED_MOTION | APPLICABLE | Global reduced-motion CSS applies. |
| LARGE_TEXT | APPLICABLE | Auto-fit cards and wrapped links support large text. |

### O-002 Emotional and Trust Design

- Desired emotional state: oriented and confident about the technical environment.
- Primary perceived risk: mistaking synthetic status for real operational data.
- Trust evidence: development eyebrow, explicit production boundary, synthetic state labels.
- Cognitive load budget: one notice, one technical-state group, one development nav.
- Autonomy: only non-mutating navigation is offered.
- Competence: labels identify source and approval status.
- Relatedness: neutral operator language without false urgency.
- Delight moment: restrained badge color only.
- Ethical conversion: no metric pressure, scarcity, sales, or hidden action.
- Child safety: no child PII or business data.
- Exit feeling: the reviewer knows what is wired and what is absent.

## SCREEN-PUBLIC-WEB-SHELL — Public Web Foundation

- Screen ID / authority: `SCREEN-PUBLIC-WEB-SHELL` / `PROVISIONAL_PENDING_ODG_009`. Owner direction on 2026-07-18 keeps this ID technical/non-canonical for CODEX-000; a future product implementation must receive its own canonical Screen ID and approved mapping.
- Purpose: prove the public Next.js runtime and shared Calm Wonder styling without creating product claims or commerce.
- Actor: anonymous local reviewer.
- Entry: local root `/` on port 3003.
- Exit: browser navigation; no product CTA.
- Primary CTA / secondary actions: none.
- Backend authorization: none; no backend call.
- Data read/write: static technical copy only.
- Feature / Use Case / Business Rule mapping: `NOT_APPLICABLE_FOR_CODEX_000`; CODEX-000 prohibits price, checkout, review, claim, urgency, account, and production connection.
- Error mapping / telemetry: not applicable because no operation occurs.
- Responsive rules: one content column up to 48 rem, fluid title, 20 px mobile margin.
- Component inventory: `ApPageShell`, `ApTrustNotice`, `ApStateBadge`.
- Prototype/source: `apps/public_web/app/page.tsx`.
- Render method/output: Playwright from the Next.js source; deterministic PNGs under `design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/`.
- Accessibility checks: heading hierarchy, semantic notice, no unreachable controls, 200% text reflow, reduced motion.
- Visual review plan: no baseline is requested by CODEX-000. A future baseline task must obtain human review at 390×844, 1280×800 and 1440×1024 for no implied product proposition, price, checkout, invented brand asset, trust/security claim, or deceptive action.

### Public Web State Matrix

| State | Applicability | Reason / source status |
|---|---|---|
| DEFAULT | APPLICABLE | Runnable static technical shell. |
| LOADING | NOT APPLICABLE | No async work exists. |
| EMPTY | NOT APPLICABLE | No collection exists. |
| SUCCESS | NOT APPLICABLE | No business outcome exists. |
| ERROR_RECOVERABLE | NOT APPLICABLE | No remote dependency exists. |
| ERROR_BLOCKING | NOT APPLICABLE | No business flow exists. |
| OFFLINE | NOT APPLICABLE | No network request is made after local render. |
| PERMISSION_REQUIRED | NOT APPLICABLE | No permission is requested. |
| PERMISSION_DENIED | NOT APPLICABLE | No protected resource exists. |
| SESSION_EXPIRED | NOT APPLICABLE | No session exists. |
| READ_ONLY | APPLICABLE | All technical copy is informational. |
| CONFIRMATION | NOT APPLICABLE | No mutation occurs. |
| DESTRUCTIVE_CONFIRMATION | NOT APPLICABLE | No destructive action exists. |
| REDUCED_MOTION | APPLICABLE | Global reduced-motion CSS applies. |
| LARGE_TEXT | APPLICABLE | Fluid typography and constrained column reflow. |

### Public Web Emotional and Trust Design

- Desired emotional state: calm clarity that the page is a provisional technical shell.
- Primary perceived risk: reading placeholder copy as a product or security claim.
- Trust evidence: explicit scope notice and absence of conversion controls.
- Cognitive load budget: one paragraph, one notice, one status badge.
- Autonomy: no funnel or forced action.
- Competence: the page states what later task is required.
- Relatedness: plain, respectful Vietnamese.
- Delight moment: restrained Calm Wonder color only.
- Ethical conversion: no price, review, scarcity, urgency, or checkout.
- Child safety: no Child Play, child targeting, profile, data, or commerce.
- Exit feeling: the reviewer knows the public runtime works but product content is undecided.

## Traceability and evidence disposition

| Screen | Use Case | Business Rule | Prototype | Screenshot | Acceptance test | Codex task | Status |
|---|---|---|---|---|---|---|---|
| O-001 | `NOT_APPLICABLE_FOR_CODEX_000` | `NOT_APPLICABLE_FOR_CODEX_000` | `apps/operator_web/app/mock-login/page.tsx` | `design/screens/bootstrap/O-001/` | `tests/e2e/web-shells.spec.ts` | CODEX-000 | TECHNICAL_EVIDENCE_ONLY |
| O-002 | `NOT_APPLICABLE_FOR_CODEX_000` | `NOT_APPLICABLE_FOR_CODEX_000` | `apps/operator_web/app/page.tsx` | `design/screens/bootstrap/O-002/` | `tests/e2e/web-shells.spec.ts` | CODEX-000 | TECHNICAL_EVIDENCE_ONLY |
| SCREEN-PUBLIC-WEB-SHELL | `NOT_APPLICABLE_FOR_CODEX_000` | `NOT_APPLICABLE_FOR_CODEX_000` | `apps/public_web/app/page.tsx` | `design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/` | `tests/e2e/web-shells.spec.ts` | CODEX-000 | TECHNICAL_EVIDENCE_ONLY |

Owner direction on 2026-07-17 states that manual review of these renders is not required for CODEX-000 because the design is already documented. Automated accessibility, trust, child-safety and ethical-conversion checks remain technical evidence. No screenshot in this delivery is an approved visual-regression baseline; human approval becomes mandatory only if a later task requests such a baseline.

## Rendered technical evidence

All images below were rendered by `pnpm render:web` from the listed Next.js source with Playwright Chromium. Large Text applies a deterministic 125% root text scale; Reduced Motion emulates the browser preference. These are technical evidence artifacts only and do not constitute a visual baseline.

### O-001

#### DEFAULT

![O-001 DEFAULT 390x844](../../../../design/screens/bootstrap/O-001/O-001__DEFAULT__390x844__v1.png)

![O-001 DEFAULT 1280x800](../../../../design/screens/bootstrap/O-001/O-001__DEFAULT__1280x800__v1.png)

![O-001 DEFAULT 1440x1024](../../../../design/screens/bootstrap/O-001/O-001__DEFAULT__1440x1024__v1.png)

#### READ_ONLY

![O-001 READ_ONLY 390x844](../../../../design/screens/bootstrap/O-001/O-001__READ_ONLY__390x844__v1.png)

![O-001 READ_ONLY 1280x800](../../../../design/screens/bootstrap/O-001/O-001__READ_ONLY__1280x800__v1.png)

![O-001 READ_ONLY 1440x1024](../../../../design/screens/bootstrap/O-001/O-001__READ_ONLY__1440x1024__v1.png)

#### REDUCED_MOTION

![O-001 REDUCED_MOTION 390x844](../../../../design/screens/bootstrap/O-001/O-001__REDUCED_MOTION__390x844__v1.png)

![O-001 REDUCED_MOTION 1280x800](../../../../design/screens/bootstrap/O-001/O-001__REDUCED_MOTION__1280x800__v1.png)

![O-001 REDUCED_MOTION 1440x1024](../../../../design/screens/bootstrap/O-001/O-001__REDUCED_MOTION__1440x1024__v1.png)

#### LARGE_TEXT

![O-001 LARGE_TEXT 390x844](../../../../design/screens/bootstrap/O-001/O-001__LARGE_TEXT__390x844__v1.png)

![O-001 LARGE_TEXT 1280x800](../../../../design/screens/bootstrap/O-001/O-001__LARGE_TEXT__1280x800__v1.png)

![O-001 LARGE_TEXT 1440x1024](../../../../design/screens/bootstrap/O-001/O-001__LARGE_TEXT__1440x1024__v1.png)

### O-002

#### DEFAULT

![O-002 DEFAULT 390x844](../../../../design/screens/bootstrap/O-002/O-002__DEFAULT__390x844__v1.png)

![O-002 DEFAULT 1280x800](../../../../design/screens/bootstrap/O-002/O-002__DEFAULT__1280x800__v1.png)

![O-002 DEFAULT 1440x1024](../../../../design/screens/bootstrap/O-002/O-002__DEFAULT__1440x1024__v1.png)

#### READ_ONLY

![O-002 READ_ONLY 390x844](../../../../design/screens/bootstrap/O-002/O-002__READ_ONLY__390x844__v1.png)

![O-002 READ_ONLY 1280x800](../../../../design/screens/bootstrap/O-002/O-002__READ_ONLY__1280x800__v1.png)

![O-002 READ_ONLY 1440x1024](../../../../design/screens/bootstrap/O-002/O-002__READ_ONLY__1440x1024__v1.png)

#### REDUCED_MOTION

![O-002 REDUCED_MOTION 390x844](../../../../design/screens/bootstrap/O-002/O-002__REDUCED_MOTION__390x844__v1.png)

![O-002 REDUCED_MOTION 1280x800](../../../../design/screens/bootstrap/O-002/O-002__REDUCED_MOTION__1280x800__v1.png)

![O-002 REDUCED_MOTION 1440x1024](../../../../design/screens/bootstrap/O-002/O-002__REDUCED_MOTION__1440x1024__v1.png)

#### LARGE_TEXT

![O-002 LARGE_TEXT 390x844](../../../../design/screens/bootstrap/O-002/O-002__LARGE_TEXT__390x844__v1.png)

![O-002 LARGE_TEXT 1280x800](../../../../design/screens/bootstrap/O-002/O-002__LARGE_TEXT__1280x800__v1.png)

![O-002 LARGE_TEXT 1440x1024](../../../../design/screens/bootstrap/O-002/O-002__LARGE_TEXT__1440x1024__v1.png)

### SCREEN-PUBLIC-WEB-SHELL

#### DEFAULT

![Public shell DEFAULT 390x844](../../../../design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/SCREEN-PUBLIC-WEB-SHELL__DEFAULT__390x844__v1.png)

![Public shell DEFAULT 1280x800](../../../../design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/SCREEN-PUBLIC-WEB-SHELL__DEFAULT__1280x800__v1.png)

![Public shell DEFAULT 1440x1024](../../../../design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/SCREEN-PUBLIC-WEB-SHELL__DEFAULT__1440x1024__v1.png)

#### READ_ONLY

![Public shell READ_ONLY 390x844](../../../../design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/SCREEN-PUBLIC-WEB-SHELL__READ_ONLY__390x844__v1.png)

![Public shell READ_ONLY 1280x800](../../../../design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/SCREEN-PUBLIC-WEB-SHELL__READ_ONLY__1280x800__v1.png)

![Public shell READ_ONLY 1440x1024](../../../../design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/SCREEN-PUBLIC-WEB-SHELL__READ_ONLY__1440x1024__v1.png)

#### REDUCED_MOTION

![Public shell REDUCED_MOTION 390x844](../../../../design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/SCREEN-PUBLIC-WEB-SHELL__REDUCED_MOTION__390x844__v1.png)

![Public shell REDUCED_MOTION 1280x800](../../../../design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/SCREEN-PUBLIC-WEB-SHELL__REDUCED_MOTION__1280x800__v1.png)

![Public shell REDUCED_MOTION 1440x1024](../../../../design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/SCREEN-PUBLIC-WEB-SHELL__REDUCED_MOTION__1440x1024__v1.png)

#### LARGE_TEXT

![Public shell LARGE_TEXT 390x844](../../../../design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/SCREEN-PUBLIC-WEB-SHELL__LARGE_TEXT__390x844__v1.png)

![Public shell LARGE_TEXT 1280x800](../../../../design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/SCREEN-PUBLIC-WEB-SHELL__LARGE_TEXT__1280x800__v1.png)

![Public shell LARGE_TEXT 1440x1024](../../../../design/screens/bootstrap/SCREEN-PUBLIC-WEB-SHELL/SCREEN-PUBLIC-WEB-SHELL__LARGE_TEXT__1440x1024__v1.png)
