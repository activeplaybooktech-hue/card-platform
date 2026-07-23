# Mobile Dependency Register

The authoritative cross-repository register is `docs/architecture/DEPENDENCY_REGISTER.md`. Mobile entries must record exact version, publisher, license, owner, alternatives, native/security risk, and installation status before `pub get`.

Rules:

- Dio only in `ap_networking`.
- Drift only in `ap_persistence`.
- Secure storage only in `ap_auth`.
- Scanner only in `ap_scanner`.
- Video/audio only in `ap_dynamic_player`.
- Motion renderers only in `ap_motion`.
- Riverpod/go_router/localization only in app composition where possible.
- Rive remains spike-only and uninstalled.
- No global package installation, prerelease, forced override, AI provider, payment SDK, Firebase, runtime font downloader, Flame, speech-to-text, or AR engine.
