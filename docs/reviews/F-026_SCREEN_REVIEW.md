# F-026 Independent Screen Review

## Review result

- Screen: `F-026 — Trung tâm nội dung ngoại tuyến`
- Baseline: `OFFLINE-CONTENT-LICENSING-1.0`
- Review date: `2026-07-23`
- Review type: independent AI-assisted accessibility, trust, child-safety and ethical-conversion review
- Technical review result: `PASS`
- `BLOCKER`: `0`
- `MAJOR`: `0`
- `MINOR`: `0`
- Human visual approval: `PENDING`; this review does not approve a visual baseline.

## Evidence reviewed

- Requirement: `docs/requirements/04_offline_content_licensing/screens/F-026.md`
- Prototype: `prototypes/offline-content-licensing/F-026/index.html`
- Deterministic renderer: `prototypes/offline-content-licensing/render-f026.cjs`
- Manifest: `design/screens/offline-content-licensing/F-026/screen-manifest.json`
- Render inventory: `design/screens/offline-content-licensing/F-026/F-026_RENDER_INVENTORY.csv`
- Visual Gherkin: `tests/acceptance/offline_content_licensing/ui/F-026_offline_content_visual.feature`
- Evidence set: 15 applicable states × 4 canonical viewports = 60 PNG files.

The renderer verifies exact PNG dimensions, deterministic fixture marker, user-language gate, zero horizontal overflow and origin scroll state before capture. The inventory records a SHA-256 digest for every PNG. No network, provider, storage, production data or generated UI image is used.

## Accessibility review — PASS

- Normal copy uses `#081A36`/`#52637B` on white or `#F4F7FB`; warning and blocking colors are accompanied by icon and text.
- Buttons are at least 48–50 logical pixels high; back/help targets are 48×48.
- Keyboard focus has a visible blue outline.
- Notice/status and dialog semantics are present; primary and secondary actions use native buttons.
- `REDUCED_MOTION` disables animation and transition while preserving state/action meaning.
- `LARGE_TEXT` removes decoration, reflows facts, preserves both actions and produces no horizontal overflow at `360x800`.
- All layouts permit vertical scroll; no action is covered by a fixed overlay.
- There is no audio/video, so caption/transcript is not applicable.

## Trust review — PASS

- `DOWNLOADED` is never presented as “ready”; success language is reserved for verified atomic activation.
- Failed target copy states that the new version is not in use and that the prior safe version remains only when that state is true.
- Metered confirmation applies to a new intent and explicitly says the choice is not silently reused.
- Local removal explains that ownership/access are unchanged and waits for in-use content.
- Recall copy says cached device access cannot bypass the current safety guidance without exposing signature/key/license jargon.
- Offline copy does not claim that cached state is permanently authoritative; it states that changes reconcile on reconnect.
- No fake badge, privacy/security claim, price, scarcity, countdown or urgency is present.

## Child-safety review — PASS

- The screen is explicitly Parent Mode and requests no permission or cost decision in Child Play.
- No ChildProfile nickname, birth data, activity history, photo, voice, location or identifier is present in source, fixture or screenshots.
- Child behavior is described only as usable content, approved fallback, calm safe stop or `SCREEN_HANDOFF`.
- No paywall, advertisement, upsell, autoplay, infinite feed, score, ranking, streak pressure, shame or generative AI/provider route is present.
- Recall and technical recovery remain adult-facing.
- Local removal copy protects an active Child Play session.

## Ethical-conversion review — PASS

- Metered data is explicit opt-in for each new DownloadIntent.
- Background permission offers a foreground-only alternative.
- Destructive removal is reversible through later re-download when still eligible and does not imply loss of rights.
- No default auto-update, automatic eviction, forced consent, hidden consequence, upgrade promise or false deadline appears.
- Blocking conditions provide back/help/safety paths and do not route to commerce.

## State review

| State | Result | Key assertion |
|---|---|---|
| DEFAULT | PASS | Verified active truth and voluntary management entry. |
| LOADING | PASS | No readiness claim while checking pack/license/safety facts. |
| EMPTY | PASS | No pack does not imply no ownership; safe discovery action. |
| SUCCESS | PASS | Ready only after verify + atomic activation. |
| ERROR_RECOVERABLE | PASS | Target failure preserves truthful old-active state. |
| ERROR_BLOCKING | PASS | Calm recall/safety guidance overrides cached allow. |
| OFFLINE | PASS | Verified local use, no AI/provider, later reconciliation. |
| PERMISSION_REQUIRED | PASS | Just-in-time adult explanation with alternative. |
| PERMISSION_DENIED | PASS | Foreground recovery; no false failure/completion. |
| SESSION_EXPIRED | PASS | Sign-in/refresh without deleting bytes or rights. |
| READ_ONLY | PASS | Visibility is not treated as authorization. |
| CONFIRMATION | PASS | Intent-specific metered consent and protected old version. |
| DESTRUCTIVE_CONFIRMATION | PASS | Session lease and rights-retention truth. |
| REDUCED_MOTION | PASS | Same actions/meaning without decorative motion. |
| LARGE_TEXT | PASS | Reflow and reachable actions without horizontal crop. |

## Review limitations and approval gate

This review establishes technical and ethical conformity of the supplied source and evidence. It does not establish subjective visual acceptance, production UI parity or a visual-regression baseline. Under the Active Playbook Screen Design Deliverable Contract, a named human reviewer must inspect the actual renders and provide timestamped evidence before `human_visual_approval.status` or the screen/module status can become `APPROVED`.
