# Design Token Pipeline

Canonical source:

`design/tokens/active-playbook.tokens.json`

Deterministic outputs:

1. `packages/ts/design-tokens/src/generated/tokens.ts`
2. `packages/ts/design-tokens/src/generated/tokens.css`
3. `packages/dart/ap_design_system/lib/src/generated/ap_tokens.g.dart`

The generator sorts object keys, preserves canonical values and writes stable LF output with a generated header. Tests compare output byte-for-byte and validate token version `1.0.0`. Platform packages may expose semantic aliases but may not copy canonical values manually.

The canonical typography token remains `Be Vietnam Pro Variable`. The approved Fontsource package exposes its static web faces under the CSS family `Be Vietnam Pro`; `ui-web` therefore declares that package family as a single platform alias before the untouched canonical token. No equivalent TTF/OTF asset is present for Flutter in CODEX-000. Owner direction on 2026-07-18 selects an explicit system-font fallback for mobile: `ApTypography.canonicalFamily` retains the token for traceability while `ApTypography.family` is `null`, allowing Flutter to use the platform default without pretending an unbundled font exists.
