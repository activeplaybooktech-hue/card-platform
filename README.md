# Active Playbook Platform

Production foundation for the Dynamic Phygital Knowledge Card Platform. CODEX-000 contains technical shells, deterministic fixtures and local-development infrastructure only. It does not implement production authentication, Household, commerce, entitlement, scanning, AI/media providers, release or manufacturing behavior.

## Prerequisites

Read [PREREQUISITES.md](PREREQUISITES.md), then run:

```powershell
pnpm run doctor
pnpm bootstrap
```

The scripts are cross-platform Node programs and are supported from Windows PowerShell. They never install operating-system tools.

## Daily commands

```powershell
pnpm format:check
pnpm lint
pnpm typecheck
pnpm test
pnpm test:contracts
pnpm test:integration
pnpm test:e2e
pnpm build
pnpm mobile:check:native
pnpm mobile:build:android-debug
```

`mobile:check:native` validates both Android and iOS runner structure/configuration on any workstation. Android debug APKs build locally with the installed SDK. The CI definition adds an Android APK smoke build on Ubuntu and an iOS no-codesign smoke build on macOS/Xcode.

Local services:

```powershell
pnpm dev:supabase
pnpm dev:temporal
pnpm dev:api
pnpm dev:operator
pnpm dev:public
pnpm dev:mobile
```

All data and fixtures in this repository are synthetic. No command connects to production.

## Safety boundaries

- No runtime generative AI/media in Child Play.
- No agent approval or publication.
- No child authentication account.
- No camera-frame persistence.
- No direct client business writes to PostgREST.
- No autoplay; handoff remains mandatory.
- Released assets and masters are immutable.

See [SOURCE_OF_TRUTH_INDEX.md](docs/architecture/SOURCE_OF_TRUTH_INDEX.md) for the authoritative document map.
