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
