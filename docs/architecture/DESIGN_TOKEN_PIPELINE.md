# Design Token Pipeline

Canonical source:

`design/tokens/active-playbook.tokens.json`

Deterministic outputs:

1. `packages/ts/design-tokens/src/generated/tokens.ts`
2. `packages/ts/design-tokens/src/generated/tokens.css`
3. `packages/dart/ap_design_system/lib/src/generated/ap_tokens.g.dart`

The generator sorts object keys, preserves canonical values and writes stable LF output with a generated header. Tests compare output byte-for-byte and validate token version `1.0.0`. Platform packages may expose semantic aliases but may not copy canonical values manually.

The canonical typography token remains `Be Vietnam Pro Variable`. The approved
Fontsource package exposes its static web faces under the CSS family
`Be Vietnam Pro`; `ui-web` therefore declares that package family as a single
platform alias before the untouched canonical token. CODEX-000 historically
used an explicit system-font fallback because no reviewed mobile binary
existed. Owner authorization on `2026-07-24` supersedes that fallback for the
active mobile baseline: `ap_design_system` packages the pinned official
variable TTF and `ApTypography.family` resolves the canonical package family.
Runtime font fetching remains prohibited.
