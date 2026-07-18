# Bootstrap Runbook

1. Confirm a clean Git branch and local checkpoint.
2. Review `PREREQUISITES.md` and run `pnpm run doctor`.
3. Run `pnpm bootstrap`; it installs repository dependencies only.
4. Run `pnpm exec playwright install chromium` after network approval.
5. Run `pnpm generate:check`, `pnpm lint`, `pnpm typecheck`, `pnpm test` and `pnpm build`.
6. Run `pnpm mobile:check:native` on every platform. Run `pnpm mobile:build:android-debug` with Android SDK/JDK; run `pnpm mobile:build:ios-debug` only on macOS/Xcode.
7. Start Supabase/Temporal only when their integration tests are required.
8. Record exact commands/results in `CODEX-000_REPORT.md`.

The bootstrap script never installs Git, Node, Flutter, Docker, Supabase, Temporal, Terraform, JDK or Android SDK.
