# Mobile Motion Rules

- Autoplay is false.
- The next episode never starts automatically.
- `maxLoopCount` is at most one.
- Only a bounded loading indicator may loop; decorative motion never loops.
- Signature motion requires a reduced-motion fallback.
- Renderer calls pass through `ApMotionPolicy` and `MotionRouter`.
- Players support play, pause, resume, and stop lifecycle operations.
- Reduced motion resolves to a static/no-op presentation and must not delay a CTA.
- Dynamic content ends in `HANDOFF_REQUIRED`.
- Rive is `SPIKE_REQUIRED` and is not installed.
- Remote assets require an immutable path, version, and SHA-256 checksum.
