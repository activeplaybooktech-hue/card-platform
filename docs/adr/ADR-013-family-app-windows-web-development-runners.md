# ADR-013: Family App Windows and Web development runners

- Status: `ACCEPTED`
- Date: `2026-07-25`
- Decision source: direct Owner approval in the implementation task
- Scope: local development, responsive review and test execution only

## Decision

Add Flutter Windows and Web runners to the existing
`apps/family_mobile` application. Both runners use `lib/main_dev.dart`, the
single `AppBootstrapCoordinator`, existing Riverpod composition, named
`go_router` routes, localization, `ap_design_system` and `ap_motion`.

The runners do not create another Flutter application, application state,
screen implementation, backend contract, production provider, hosted Web
deployment or Windows/Web release channel.

The Web runner is buildable with the pinned Flutter SDK and the existing local
Chrome installation. Its custom Flutter bootstrap resolves CanvasKit from the
matching files served/bundled by the Flutter build instead of a public runtime
asset host; local startup therefore does not depend on external network access.
The Windows runner source is accepted, but native build
and execution remain blocked on this workstation until a separately reviewed
Visual Studio `Desktop development with C++` toolchain is available.

## Brand and release boundary

Flutter template icons are not approved Active Playbook brand masters and are
removed from the new runners. Production app-icon exports remain
`[OWNER DECISION REQUIRED]`. Windows/Web production signing, packaging,
hosting, authentication and distribution require separate decisions.

## Consequences

- F-001 and development galleries can run in a browser without a phone.
- Responsive, localization, semantics and motion behavior continue to be
  verified from the same Dart source.
- Web build output is local evidence only and is not a visual baseline.
- Web startup loads CanvasKit from the local build output; there is no gstatic
  runtime dependency, account, request-priced API or remote fallback.
- Windows source/configuration checks can pass without pretending that the
  missing native compiler is installed.
- No OpenAPI, event, database, permission or screen-state contract changes.

## Rollback

Remove `apps/family_mobile/web`, `apps/family_mobile/windows`, their entries in
`.metadata`, and the associated scripts/VS Code configurations. No data
migration, account cleanup or backend rollback is required.
