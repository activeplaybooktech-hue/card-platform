# Active Playbook Family Mobile

Development-only Flutter shell for CODEX-000.

- Android application ID: `com.activeplaybook.family`
- iOS bundle identifier: `com.activeplaybook.family`
- Display name: `Active Playbook`
- Organization/reverse-domain namespace: `com.activeplaybook`

Native debug smoke commands are run from the repository root:

```shell
pnpm mobile:check:native
pnpm mobile:build:android-debug
pnpm mobile:build:web
```

## Staging on a real Android device

Staging is production-like: it calls the configured first-party Core API and
never composes development fixtures. Copy and fill the ignored public
configuration before running it:

```powershell
Copy-Item config/staging/mobile.dart-defines.example.json config/staging/mobile.dart-defines.json
corepack pnpm mobile:staging:preflight
corepack pnpm mobile:run:staging
```

Use `Family Mobile: Staging Android (chọn thiết bị)` in VS Code after the same
preflight passes. A debug staging APK uses:

```powershell
corepack pnpm mobile:build:staging
```

For a local Chrome process connected to the same real staging API/data, use
`Family Mobile: Staging Web Real Data (Chrome)` or:

```powershell
corepack pnpm mobile:run:web:staging
```

The browser origin is fixed to `http://127.0.0.1:7358`; the Core API staging
environment must include that exact value in `AP_WEB_ALLOWED_ORIGINS`. CORS is
an explicit allowlist and credentials remain bearer-based, never browser
cookies or direct Supabase access.

To use the real Core API/PostgreSQL/RLS stack entirely on the workstation,
without Flutter fixtures:

```powershell
corepack pnpm dev:supabase
corepack pnpm dev:local-real
```

This launches `main_local_real.dart` at `http://127.0.0.1:7358` and targets
Core API at `http://127.0.0.1:3001`. Loopback HTTP is accepted only by this
explicit local-real staging entrypoint. Household data is persisted in local
Supabase; local identity proof remains synthetic and does not qualify as a
staging SMTP/Passkey test. The ignored `AP_LOCAL_IDENTITY_PROOF` must contain
digits only because the OTP screen deliberately rejects non-numeric input.

A release AAB additionally requires the Owner-controlled ignored
`android/key.properties` and keystore:

```powershell
corepack pnpm mobile:build:staging:release
```

CI uses `mobile:build:staging:smoke` with a deliberately non-deployable example
endpoint. Deployable staging commands reject that placeholder. See
`docs/runbooks/STAGING_REAL_DEVICE_RUNBOOK.md` for the Owner/Codex handoff,
remote migration, provider and device test sequence.

## Run and test with VS Code

Open the repository root (the directory containing `package.json`) in VS Code.
The repository includes `.vscode/launch.json` and `.vscode/tasks.json`; it does
not install editor extensions automatically.

To run the development app on a connected Android phone or Android Emulator:

1. Install the reviewed official Flutter and Dart extensions for VS Code if
   they are not already available. The current reviewed local baseline is
   `Dart-Code.flutter@3.138.0` and `Dart-Code.dart-code@3.138.0`.
2. Run `Flutter: Select Device` from the Command Palette and select the Android
   phone or emulator.
3. Open **Run and Debug**, select
   `Family Mobile: Dev (chọn thiết bị Android)`, then press `F5`.

The launch configuration always uses Android flavor `dev` and
`lib/main_dev.dart`. It does not select a production environment or hard-code a
developer-specific device ID.

To run the same development entrypoint without a phone:

- select `Family Mobile: Dev Web (Chrome)` and press `F5`; or
- run `pnpm mobile:run:web` from the repository root.

For a stable visual-review URL that can be reopened without sharing Flutter's
single debug browser session, run the VS Code task
`Family Mobile: Preview Dev Web`. The task builds first, then serves the
verified build at `http://127.0.0.1:7357`. Equivalent root commands are:

```shell
corepack pnpm mobile:build:web
corepack pnpm mobile:preview:web
```

The preview binds to localhost only, disables browser caching and adds no
runtime dependency. Rebuild before previewing new source changes.

The Web runner is local-development only. It reuses the same bootstrap,
Riverpod composition, named routes, localization, design system and F-001
implementation as Android; it does not add production networking, browser
authentication or a separate application. `web/flutter_bootstrap.js` points
CanvasKit at the files served by the same Flutter runner, so an offline or
restricted-network workstation does not remain on a blank page while waiting
for a public asset host.

`Family Mobile: Dev Windows` and `pnpm mobile:run:windows` are also registered.
The source runner is approved, but a Windows native build requires Visual
Studio with the `Desktop development with C++` workload. That toolchain is not
installed on the current workstation and is not installed automatically.

The development build includes deterministic Identity/Household entries for
visual and state testing. F-037 can open F-009 invitation response and F-039
member detail; F-039 can open F-040 child-scope selection and resume through
F-053 recent authentication. The direct route paths
`/dev/invite-response` and `/dev/family-member-detail` are development-only.
Invitation proof is passed in router memory, never in the URL. Production
exposure still follows the screen-specific route/contract gates.

Tests that do not require a phone can run on the computer through **Run and
Debug**:

- `Identity/Household: Chạy test trên máy tính`;
- `Family Mobile: Chạy toàn bộ app test trên máy tính`.

Repository checks are available from **Terminal → Run Task**:

- `Family Mobile: Doctor`;
- `Family Mobile: Analyze`;
- `Identity/Household: Test`;
- `Family Mobile: Test Flutter workspace`;
- `Family Mobile: Native check`;
- `Family Mobile: Build Dev APK`.
- `Family Mobile: Build Dev Web`;
- `Family Mobile: Preview Dev Web`;
- `Family Mobile: Build Dev Windows`.

Equivalent root commands are:

```shell
pnpm mobile:doctor
pnpm mobile:analyze
pnpm mobile:test:identity-household
pnpm test:flutter
pnpm mobile:check:native
pnpm mobile:build:dev
pnpm mobile:build:web
pnpm mobile:build:windows
```

Windows and Web runners are approved only for local development, responsive
review and test execution. This approval does not create a Windows/Web
production release, deployment target, public hosting route, authentication
provider or platform-specific product behavior.

The iOS runner is structure/configuration checked on Windows. A complete iOS build requires macOS/Xcode and is represented by the no-codesign macOS CI job. Native release signing, production credentials, provider integrations and business features are intentionally absent.

The Android/iOS Flutter-generated launcher and launch-screen assets remain
scaffold-only debug placeholders. Generated Flutter placeholder icons were
removed from the new Web/Windows runners. An approved app-icon export remains
`[OWNER DECISION REQUIRED]` and is not inferred from the provisional raster
brand assets. None of these runner assets is a visual regression baseline.
