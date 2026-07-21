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
```

The iOS runner is structure/configuration checked on Windows. A complete iOS build requires macOS/Xcode and is represented by the no-codesign macOS CI job. Native release signing, production credentials, provider integrations and business features are intentionally absent.

The Flutter-generated launcher and launch-screen assets are scaffold-only debug placeholders. They are not approved Active Playbook brand masters or visual regression baselines.
