# ADR-014 — Adaptive window layout for Family App

- Status: Accepted
- Date: 2026-07-25
- Decision: `OD-073`
- Scope: Flutter Family App and deterministic mobile prototypes

## Context

F-001 painted its gradient inside a centered 720 logical-pixel container. At
tablet/web widths the outer canvas remained visible as a second background, the
header inherited a phone-sized alignment and a short wide window retained the
long stacked composition.

Modern mobile windows can resize through tablet multitasking, desktop/web
runners, foldable states and accessibility settings. Device model and
orientation are not stable layout inputs.

## Decision

- Classify the current app window as compact `<600`, medium `600–839`, expanded
  `840–1199` or large `>=1200` logical pixels.
- Use `MediaQuery.sizeOf` for app-window decisions, `LayoutBuilder` for local
  component constraints and `SafeArea` for intrusions.
- The viewport shell owns background, gradient and ambient decoration.
  Max-width applies only to content rails.
- Canonical limits are `1120` general content, `960` Trust content and `520`
  readable/status/action content. Canonical horizontal padding is
  `20/32/48/64`.
- Composition may change from stacked to side-by-side using available width and
  height; it must not branch on device name, platform or orientation.
- Reflow preserves semantic/focus order and has scroll fallback.

## Consequences

- Tablet and resizable runners no longer expose an accidental phone canvas.
- Shared tests must cover breakpoint edges, short-height windows, tablet
  portrait, text scaling and full-viewport paint.
- Existing screen candidates affected by this policy require a new version and
  human visual review; old evidence remains immutable and traceable.
- No API, database, provider, paid service or new runtime dependency is added.

## References

- Flutter adaptive and responsive design guidance.
- Android window size classes.
- Apple layout and accessibility guidance for resizable iPad windows and
  Dynamic Type.
