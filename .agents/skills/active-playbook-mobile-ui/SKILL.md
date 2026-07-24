---
name: active-playbook-mobile-ui
description: Implement or review Active Playbook Flutter screens, shared components, common states, navigation shells, localization, accessibility, goldens, and motion safety. Use for any Family App, Parent Mode, Child Play, scan, handoff, dialog, bottom sheet, or mobile UI change.
---

# Active Playbook Mobile UI

## Read first

Read root and app `AGENTS.md`, the approved task/Functional Requirement, applicable Business Rules, permission/error/screen catalogues, owner decisions, and:

- `docs/design/ACTIVE_PLAYBOOK_CALM_WONDER_DESIGN_STANDARD.md`
- `docs/design/SCREEN_DESIGN_DELIVERABLE_CONTRACT.md`
- `design/tokens/active-playbook.tokens.json`
- `design/brand/README.md`
- `docs/mobile/MOBILE_ARCHITECTURE.md`
- `docs/mobile/MOBILE_UI_RULES.md`
- `docs/mobile/COMPONENT_CATALOGUE.md`
- `docs/mobile/COMMON_STATE_MODEL.md`
- `docs/mobile/MOTION_RULES.md`
- `docs/mobile/ROUTE_AND_SHELL_CONVENTIONS.md`
- `docs/mobile/UI_DUPLICATION_POLICY.md`

Use `active-playbook-screen-design` as well when a screen or meaningful UI state changes.

## Workflow

1. Confirm approved scope, actor, plane, authorization, data, errors, events, and all 15 screen states.
2. Search `COMPONENT_CATALOGUE.md` and existing package APIs before creating a widget.
3. Keep domain-specific widgets in their feature until reuse and stability justify promotion.
4. Put UI/application/domain/data responsibilities in separate layers.
5. Use `ApScreenState<T>` and `ApStateView<T>`; never model loading, error, offline, and empty with independent booleans.
6. Use the explicit header and shell for the plane; never create a universal configurable header.
7. Route app navigation through named go_router abstractions. Use Navigator only for an approved local dialog or nested flow.
8. Source visible and accessibility copy from semantic localization keys. Run the user-facing language gate before rendering.
9. Use canonical tokens through the design-system facade. Do not hard-code colors, spacing, radii, elevation, typography, or motion duration.
10. Call networking, persistence, credential storage, scanner, media, and motion libraries only through the owning package adapter—not from widgets.
11. Add unit/widget/semantics/localization/reduced-motion tests and deterministic golden candidates for applicable viewports and text scales.
12. Keep golden and visual approval `PENDING_HUMAN_REVIEW`; never create or replace an approved baseline autonomously.

## Ownership

- `ap_networking`: Dio, connectivity hint, cancellation, timeout, retry and error mapping.
- `ap_persistence`: Drift, transactions, migrations and local stores.
- `ap_auth`: secure credential storage, account access, recent-auth and parent-gate ports.
- `ap_scanner`: scanner adapter and camera lifecycle. Never persist or upload camera frames by default.
- `ap_dynamic_player`: video/audio adapters, captions, playback state and mandatory handoff.
- `ap_motion`: native/Lottie/video/Rive routing, policy, lifecycle and reduced-motion behavior. Rive remains spike-only until separately approved.
- `ap_design_system`: tokens, theme, shared components, states, headers and shells.
- `family_mobile`: composition, providers, localization and named navigation only.

Platform-core tasks must reuse the single `AppBootstrapCoordinator`, typed
runtime configuration, typed feature flags, global error boundary, lifecycle
coordinator and provider-neutral telemetry/security ports. A feature must not
create local replacements or read compile-time environment values directly.

Do not create global `common`, `utils`, `helpers`, `misc`, or `shared` folders.

## Child Play and motion safety

- Keep one primary action and a natural stopping point.
- Do not expose commerce, billing, account, premium, advertising, ranking, streak pressure, or shame feedback.
- Never autoplay dynamic content or the next episode.
- Require `HANDOFF_REQUIRED` after dynamic content.
- Set autoplay false, reject decorative/infinite loops, bound the loading exception, and provide reduced-motion fallback.
- Pause/resume renderers with app lifecycle; decorative motion must not delay a CTA.
- Do not use runtime generative AI/media.

## Brand, privacy, and evidence

- Render logo only through `ApLogo` using supplied approved assets; never redraw, recolor, crop, distort, or typeset it.
- Do not download fonts at runtime. If the official mobile font is absent, keep the documented system fallback and font acquisition blocker.
- Use deterministic synthetic data only; never production secrets or real child data.
- Do not infer backend authorization from UI visibility.
- Render screenshots only from runnable source after copy, UTF-8, accessibility, trust, child-safety, and ethical-conversion checks.
