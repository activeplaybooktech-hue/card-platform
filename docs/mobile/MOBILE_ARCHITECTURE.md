# Mobile Architecture

The Family app is a Dart Pub Workspace member using feature-first, layered architecture:

```text
UI widget -> application controller/provider -> domain port -> owning adapter
```

Widgets consume localized copy, `ApScreenState<T>`, design-system components, and named routes. They do not call HTTP, databases, credential storage, permissions, scanners, media players, or motion renderers.

Package ownership is capability-based:

- `ap_foundation`: provider-neutral results, failures, common screen/action states.
- `ap_design_system`: canonical tokens, theme, reusable controls, state renderer, headers, and shells.
- `ap_motion`: policy, renderer routing, lifecycle, reduced-motion resolution, and motion widgets.
- `ap_networking`, `ap_persistence`, `ap_auth`, `ap_scanner`, `ap_dynamic_player`: capability ports/adapters.
- `ap_content_runtime`, `ap_telemetry`, `ap_testing`: content resolution, redacted signals, deterministic fixtures/harnesses.
- `family_mobile`: localization, Riverpod composition, routes, and feature UI.

Production business features require separate approved tasks and contracts.

## Local development platform matrix

| Platform | Entrypoint | Purpose | Status |
|---|---|---|---|
| Android | `main_dev.dart`, `main_staging.dart`, `main_prod.dart` with native flavors | Primary Family App development/release baseline | IMPLEMENTED |
| iOS | Standard runner with approved bundle identifier | Native structure and macOS no-codesign verification | IMPLEMENTED |
| Web | `main_dev.dart` | Local responsive review and test without a phone | IMPLEMENTED_DEV_ONLY |
| Windows | `main_dev.dart` | Local desktop review and test | RUNNER_IMPLEMENTED / BUILD_TOOLCHAIN_BLOCKED |

Windows/Web reuse the same application boundary and do not create another
bootstrap, state store, router or product contract. Production Windows/Web
release, hosting, signing and platform-specific providers are outside ADR-013.
