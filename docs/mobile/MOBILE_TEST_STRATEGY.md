# Mobile Test Strategy

Use many pure-Dart unit tests, widget/semantics/localization tests, repository
integration tests and a small critical-flow device harness. Fakes provide
clock, config, flags, telemetry and lifecycle. Golden candidates stay
deterministic and `PENDING_HUMAN_REVIEW`; Patrol and native provider tooling are
not installed in CODEX-MOBILE-010.
