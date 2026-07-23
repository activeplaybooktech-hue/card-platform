# CR-OCL-IMP-006 — Operator Screen Authority

- Status: `OPEN_REQUIRES_PRODUCT_OWNER_SCREEN_DECISION`
- Priority: `P0_OPERATOR_UI_BLOCKER`
- Owners: Product Owner; UX Owner; Operator Product Owner; Security; Release
- Requirement change: `NEW_SCREEN_REQUIREMENT_ONLY_AFTER_APPROVAL`

## Gap

`OCL-SF-011` and `OCL-SF-012` require Operator Console workflows, but the approved P0 traceability states `NO_P0_OPERATOR_SCREEN`. The screen-design contract prohibits inventing a canonical Screen ID, state matrix, prototype or golden evidence.

## Requested decision

Approve canonical Screen ID(s), scope and priority for:

1. pack definition/build/validation/approval/distribution;
2. recall/key/trust/integrity-incident operations.

The decision must define whether these are one or multiple screens and map them into the canonical `F-*`/`O-*` catalogue.

## Mandatory gates after approval

- Full Functional Screen Requirement and 15-state applicability matrix.
- Trust Layer, backend authorization and explicit SoD/dual control.
- No Agent approval affordance.
- Deterministic synthetic prototype/component, screenshots and manifest.
- Accessibility, trust, security and ethical-conversion reviews.
- Human visual approval before production golden baseline.

## Acceptance

Until this CR is approved, `OCL-IMP-WEB-01/02` remain blocked and no Operator screen/source/screenshot file is created.
