# TASK-MOBILE-UI-012 — Adaptive window layout

- Decision: `OD-073`
- Architecture: `ADR-014`
- Scope: Family App shared layout primitives and F-001 responsive correction.
- Contract/database/event change: none.
- Dependency/runtime-cost change: none.
- Visual status: `PENDING_HUMAN_REVIEW`.

## Problem

The prior F-001 prototype and Flutter shell constrained the entire painted page
to a 720 logical-pixel phone canvas. On tablet/web this exposed a different
outer background and kept the header/status at positions inherited from the
phone rail.

## Approved implementation

1. Add canonical window classes and adaptive layout spacing to token version
   `1.1.0`.
2. Paint Trust launch background/ambient decoration across the full viewport.
3. Constrain content independently: general `1120`, Trust `960`, readable
   status/action `520`.
4. Reflow header text and use a side-by-side F-001 composition only when local
   width and height permit; retain stacked reading order otherwise.
5. Update F-001 prototype, requirement, manifest, gallery, Flutter widget tests,
   deterministic candidates and both UI skills.

## Acceptance

- No unintended background seam/pillarbox at `1024×1366`.
- `Khởi động an toàn` aligns to the trailing edge of the responsive header rail
  and reflows without truncation at large text.
- Breakpoint-edge tests pass at `599/600`, `839/840`, `1199/1200`.
- `1024×768` uses the compact-height two-column composition; `1024×1366` keeps
  the vertical flow.
- Existing state, motion, Reduce Motion, localization, semantics and safe actions
  remain unchanged.
- Prototype v5 and Flutter v4 candidates remain `PENDING_HUMAN_REVIEW`; no
  approved baseline is created or replaced.
