# ADR-016: Family App staging and real-device gate

- Status: Accepted
- Date: 2026-07-29
- Decision authority: Owner directive to prepare staging and real-device
  validation without delegating repository work back to the Owner
- Supersedes: none
- Extends: ADR-012, ADR-013 and ADR-015

## Context

The Family App had an Android `staging` flavor, but it composed the same
synthetic gateways as development and accepted the bundled
`https://staging.invalid` endpoint. The generic staging build did not bind
build metadata, Android release signing was absent, and server configuration
did not recognize `APP_ENV=staging`. A successful staging build could
therefore look complete while exercising no deployed Identity/Household
contract.

Remote infrastructure is intentionally not selected in the repository.
Creating provider accounts, accepting a paid plan, owning DNS, managing
signing keys and accepting app-store agreements require the Owner. Repository
configuration, validation and deterministic builds do not.

## Decision

1. Only the `dev` flavor may compose synthetic mobile gateways or advertise
   `allowMockProviders=true`. Staging and production use their first-party Core
   API adapters and fail closed for capabilities without a production
   platform/provider adapter.
2. A deployable staging mobile build requires an ignored JSON configuration
   containing an HTTPS Core API endpoint and immutable build metadata.
   Placeholder, local, credential-bearing and secret-like public values fail
   preflight.
3. Staging Core API configuration is held in an ignored environment file or
   an equivalent deployment secret store. Preflight requires Supabase
   provider mode, a non-local PostgreSQL endpoint and excludes all local
   synthetic identity shortcuts. Values are never printed.
4. Android staging debug builds are for direct USB validation. A staging
   release is an AAB signed with an Owner-controlled upload key. The build
   never falls back to debug signing.
5. CI compiles staging with the committed non-deployable example only. The
   example is permitted for compilation smoke and rejected by every
   deployable run/build command.
6. Remote database migration, Core API deployment, DNS, TLS, custom SMTP,
   Passkey association, device attestation and store distribution start only
   after the Owner has created/selected the corresponding account and
   approved its cost classification.
7. Real-device acceptance uses synthetic tester identities and minimal child
   aliases. It never uses real child data.
8. Local execution may use real staging data. Chrome runs at the fixed origin
   `http://127.0.0.1:7358` through a browser HTTP transport; Core API exposes
   an explicit CORS allowlist. Android USB and Chrome both call the same HTTPS
   Core API and never call Supabase directly.
9. A separate `main_local_real.dart` development entrypoint may use staging
   composition against a loopback Core API. It permits HTTP only for a
   loopback host, disables Flutter synthetic gateways, and persists commands
   through the local Core API/PostgreSQL/RLS stack. Local synthetic identity
   proof remains explicitly non-production and is not equivalent to staging
   email delivery.

## Compatibility and security

- Existing `dev`, Web and Windows development flows remain synthetic.
- Staging becomes stricter; a previously successful unconfigured staging
  command now fails before Flutter starts. This is intentional.
- Mobile clients continue to call only Core API. Provider and database
  credentials remain server-side.
- Android main includes Internet permission because release manifests do not
  inherit debug/profile permissions.
- Signing, provider and deployment secrets are ignored. Preflight reports
  field names only.

## Rollout and rollback

Roll out in this order: create isolated staging accounts, validate local
configuration, dry-run and apply migrations, deploy Core API, verify health,
run staging debug on USB, then upload a signed AAB to an internal track.

Rollback disables the staging deployment and internal release, restores the
previous Core API artifact, and forward-fixes database changes according to
their migration notes. Do not edit an applied migration or expose a local
synthetic provider to restore service.

## Consequences

- Staging now measures the production adapter path instead of the development
  fixture path.
- Account creation, secret entry, DNS ownership, signing-key custody and legal
  agreements remain explicit Owner actions.
- Passkey, OS notification delivery, device attestation, signed offline
  authorization and external outbox delivery remain unavailable until their
  platform/provider contracts and accounts are configured.
