# ADR-012: Mobile platform core

- Status: `PROVISIONAL`
- Date: `2026-07-23`
- Decision source: approved `CODEX-MOBILE-010` implementation plan

Keep Flutter `3.44.6`, Dart `3.12.2` and the existing Pub Workspace. Add
provider-neutral `ap_runtime_config`, `ap_feature_flags` and `ap_security`
packages. Keep screen state in `ap_foundation` and expand `ap_telemetry` rather
than creating duplicate `ap_ui_state` or `ap_observability` packages.

The app uses dev, staging and prod entrypoints, typed public configuration, one
bootstrap coordinator, global error boundaries and lifecycle policy. Native
provider SDKs, production credentials, production networking and business
features remain outside this decision.

Android identifiers are:

- dev: `com.activeplaybook.family.dev`
- staging: `com.activeplaybook.family.staging`
- prod: `com.activeplaybook.family`

iOS scheme/configuration implementation remains pending macOS verification.
Environment icon badges remain blocked on approved brand assets.
