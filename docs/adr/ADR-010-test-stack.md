# ADR-010: Test stack

- Status: `ACCEPTED`
- Date: `2026-07-17`
- Decision source: Owner-approved CODEX-000 plan

Use Vitest, Testing Library, Storybook, Playwright, Flutter test/native goldens, pgTAP and provider-free Temporal tests. `golden_toolkit` is rejected because its current SDK constraint is incompatible with Dart 3.
