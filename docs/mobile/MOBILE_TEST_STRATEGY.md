# Mobile Test Strategy

Use many pure-Dart unit tests, widget/semantics/localization tests, repository
integration tests and a small critical-flow device harness. Fakes provide
clock, config, flags, telemetry and lifecycle. Golden candidates stay
deterministic and `PENDING_HUMAN_REVIEW`; Patrol and native provider tooling are
not installed in CODEX-MOBILE-010.

The Web development runner provides a local interactive smoke surface using
the same `main_dev.dart` entrypoint. It supplements but does not replace widget,
semantics, reduced-motion or deterministic golden coverage. Windows runner
source/configuration is checked on every native structure check; native build
remains an explicit toolchain gate until Visual Studio C++ is reviewed and
available.
