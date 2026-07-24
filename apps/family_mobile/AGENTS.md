# Family Mobile Rules

## Architecture and ownership

- Use feature-first UI/application/domain/data separation.
- Search `docs/mobile/COMPONENT_CATALOGUE.md` before creating a widget.
- Do not create `common`, `utils`, `helpers`, `misc`, or `shared` dumping grounds.
- Keep a domain component in its feature until stable reuse justifies promotion.
- Widgets must not import Dio, Drift, secure storage, permission, scanner, video, audio, Lottie, Rive, or other provider libraries.
- Use Riverpod for state/composition and named go_router abstractions for app navigation.
- Do not call `Navigator` except for an approved local dialog or nested flow.

## UI foundation

- Use `ApScreenState<T>` and `ApStateView<T>`; do not combine independent loading/error/offline/empty booleans.
- Reuse explicit headers and shells. Do not create another generic or universal header.
- Use design tokens; do not hard-code color, spacing, radius, elevation, typography, breakpoint, or motion duration.
- Render logo only through `ApLogo` with supplied approved brand assets.
- Source all visible and accessibility copy from semantic localization keys.
- Every shared component needs widget and semantics coverage.
- Test applicable screens at text scales `1.0`, `1.3`, and `2.0`.

## Child Play and motion

- Keep Parent Mode and Child Play visually distinct.
- Child Play has one primary action, no commerce, and a natural stopping point.
- Never autoplay dynamic content or the next episode.
- Dynamic content must end in `HANDOFF_REQUIRED`.
- Route motion through `ap_motion`; do not import renderer packages from features.
- Reject decorative/infinite loops and provide reduced-motion behavior.
- Rive remains spike-only and must not be installed without separate approval.

## Safety and evidence

- Never enable production networking, real authentication, camera persistence, runtime generative AI/media, or production data in CODEX-MOBILE-000.
- Connectivity is only a network-type hint, never proof of Internet reachability.
- Never log credentials or secure-storage values.
- Development galleries must be absent from production routes.
- Use deterministic synthetic fixtures.
- Golden candidates must be rendered from code; approved baselines require explicit human visual approval.

## Platform core

- Do not create a second app bootstrap, root pubspec, or cross-cutting package.
- Features must consume typed `ApRuntimeConfig`; they must not read environment values directly.
- Feature flags use typed `FeatureFlagKey<T>` values and safe defaults, never loose strings.
- Uncaught errors are owned by the application boundary, not individual screens.
- Use the canonical breakpoint policy and never lock orientation without an approved decision.
- Preserve large-text and reduced-motion behavior.
- Never log a raw model or call an observability vendor directly.
- Model presentation with sealed states, not independent booleans.
- Register and approve every dependency before installation.
- Debug-mode performance results are not production benchmarks.
- Client integrity hints never act as the only hard-block signal.
- Feature tasks must not weaken the shared security policy.
