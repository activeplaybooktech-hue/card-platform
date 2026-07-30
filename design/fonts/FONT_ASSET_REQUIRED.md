# Mobile Font Asset Required

Status: `RESOLVED_OWNER_AUTHORIZED_2026_07_24`

The canonical family is `Be Vietnam Pro Variable`. The owner authorized the
official non-italic variable TTF for mobile integration on `2026-07-24`.

Resolved asset:

- File: `packages/dart/ap_design_system/assets/fonts/BeVietnamPro[wght].ttf`
- Publisher: The Be Vietnam Pro Project Authors / BetterGUI
- Upstream: `https://github.com/bettergui/BeVietnamPro`
- Pinned commit: `804e62d81abbbcdcce5686069c69b41b8c245192`
- License: SIL Open Font License 1.1
- SHA-256:
  `2E7F074803B2252224A55EBC3112D19E2E844B5EDEE4DCF1E91E254F78E69F4C`
- Variable axis: `wght`, `100`–`900`, default `400`
- Verified Vietnamese coverage: all 146 code points in the repository coverage
  check are present.

The binary is compiled into the mobile application through
`ap_design_system`; no runtime download, CDN request or provider call is
allowed. Replacement or modification requires a new immutable file, source
pin, checksum and review record.

Owner authorization closes asset supply and license-source gates. Human
typography/visual approval remains `PENDING_HUMAN_REVIEW` and is not implied by
binary authorization.
