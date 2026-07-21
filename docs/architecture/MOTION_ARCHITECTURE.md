# Motion Architecture

`packages/dart/ap_motion` separates UI intent, policy and renderer implementation.

## Invariants

- Autoplay defaults to `false`.
- Decorative infinite loops are forbidden.
- A bounded loading indicator is the only loop exception in CODEX-000.
- Every signature motion has a reduced-motion fallback.
- Remote assets require version and checksum metadata.
- `lottie`, `rive` and `video` are routable enum values but have no installed renderer dependency.
- Dynamic content must reach `HANDOFF_REQUIRED`; there is no `AUTOPLAY_NEXT` state.
- No runtime generative AI/media exists in the Family application.

The development Motion Lab is compile-time/debug gated and absent from production navigation.
