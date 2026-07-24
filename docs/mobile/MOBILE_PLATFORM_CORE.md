# Mobile Platform Core

CODEX-MOBILE-010 extends the existing Family app; it does not create another
Flutter application. Data flows from widget to controller/use case, repository
port and local/remote adapter. Cross-cutting behavior is composed at the app
boundary.

The core owns typed configuration, safe feature flags, semantic update policy,
bootstrap, error boundaries, lifecycle, accessibility/adaptive policies,
redacted observability and security ports. Production providers and business
features are explicitly excluded.
