# TASK-MOBILE-PLATFORM-011 — Family App Windows/Web development runners

- Status: `IMPLEMENTED_WEB_WINDOWS_SOURCE_PENDING_TOOLCHAIN`
- Owner approval: `APPROVED 2026-07-25`
- Decision: `OD-072`
- ADR: `ADR-013`
- Runtime scope: local development and test only

## Approved outcome

The existing Family App receives Web and Windows runner source under
`apps/family_mobile`. Both target `lib/main_dev.dart` and reuse the canonical
bootstrap, routing, localization, design system, motion package and F-001
feature implementation.

No separate app, production release, hosted deployment, platform-specific
product behavior, real authentication, production networking or visual
baseline is introduced.

## Files

- `apps/family_mobile/web/`
- `apps/family_mobile/windows/`
- `apps/family_mobile/.metadata`
- `.vscode/launch.json`
- `.vscode/tasks.json`
- `tools/scripts/flutter-workspace.mjs`
- `tools/scripts/native-mobile-check.mjs`
- `package.json`
- architecture, dependency, cost and Family App documentation

## Acceptance and evidence

- `pnpm mobile:check:native`: must validate Android, iOS, Web and Windows
  runner structure and reject generated placeholder icons.
- `pnpm mobile:build:web`: must build `lib/main_dev.dart`.
- `pnpm mobile:run:web`: must serve the app locally and connect a browser.
- `pnpm mobile:analyze`: must report no issues.
- `pnpm mobile:test:identity-household` and `pnpm test:flutter`: must pass.
- `pnpm mobile:build:windows`: expected to remain blocked until Visual Studio
  with `Desktop development with C++` is installed and separately reviewed.

## Security, privacy and visual boundary

- Synthetic development services only.
- No runtime font, media or generative asset download.
- No direct provider or PostgREST business access.
- No Flutter template icon is presented as an Active Playbook brand master.
- Existing golden candidates and human visual approval stay unchanged and
  `PENDING_HUMAN_REVIEW`.

## Rollback

Follow ADR-013. Removing the runners does not change application data,
contracts, migrations or backend behavior.
