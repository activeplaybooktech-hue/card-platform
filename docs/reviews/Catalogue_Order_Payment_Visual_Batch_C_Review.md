# Catalogue, Order & Payment — Visual Batch C Review

## Status

| Field | Value |
|---|---|
| Scope | `F-017`, `F-047`, `SCREEN-COP-ORDER-PROBLEM`, `SCREEN-COP-ORDER-PROBLEM-STATUS` |
| Automated/source review | `PASS_WITH_OWNER_BLOCKERS` |
| Human visual approval | `PENDING` |
| Baseline | `NOT_CREATED` |
| Date | 2026-07-21 |

This is source/render/trust evidence, not human approval. The two `SCREEN-COP-*` IDs remain provisional and are not made canonical by this review.

## Evidence inventory

- 4 requirements and manifests; 60 required state rows.
- 52 applicable, 8 not applicable.
- 49 renderable states across `390x844` and `1440x1024`: 98 PNG.
- 3 `RENDER_BLOCKED_OWNER_DECISION` states with zero PNG:
  - `F-047/CONFIRMATION`;
  - `F-047/DESTRUCTIVE_CONFIRMATION`;
  - `SCREEN-COP-ORDER-PROBLEM-STATUS/SUCCESS`.
- Runnable source: `prototypes/catalogue-order-payment/`.
- Render method: `STATIC_HTML_CHROME_HEADLESS`; all 98 output images passed the user-facing language gate.

## Trust review

### F-017 Order detail

- Separates verified payment, digital fulfillment, physical fulfillment and rights provisioning.
- Does not imply that payment success proves delivery or creates ownership/entitlement.
- Reporting an Order problem is explicitly inert at creation.
- Guarded unpaid cancellation does not become a money-adjustment shortcut.

### F-047 Subscription

- Separates owned core from subscription-only rights.
- Explicitly retains purchased digital core when no active subscription exists.
- Does not invent price, renewal/retry date, proration, cancellation timing or effect.
- Final renewal/cancellation confirmation states remain blocked.

### Order Problem and Mandatory Remedy

- Order Problem form is minimal and allows text-only reporting when attachment permission is absent/denied.
- Case creation changes no money, fulfillment or rights and promises no result or SLA.
- Status shows recorded → evidence checking → no conclusion, without inventing an outcome.
- Any mandatory effect requires verified source, exact effect, independent authorization and durable audit.
- Exact customer outcome remains blocked until the remedy matrix/effect and Legal wording are approved.

## No-refund boundary

Legacy Batch C described a Refund branch. The approved Product Owner decision and current task replace it with Order Problem plus controlled mandatory remedy/payment correction. Batch C contains no Refund Eligibility, Refund Request, Refund Status, Refund Queue, Refund Review, refund CTA/entity/state/event or direct entitlement mutation.

The copy also avoids an absolute claim that every legally mandatory money remedy is impossible.

## Accessibility and language

Source/automated checks passed for semantic structure, labels, visible focus, control sizing, text-plus-color status, optional evidence path, responsive reflow, reduced motion and large text. Plain Vietnamese is used on the UI; internal IDs, state/API/backend/audit/decision vocabulary is absent.

Manual keyboard, screen-reader, zoom and assistive-technology review remain `PENDING_HUMAN_REVIEW`.

## Representative inspection

Reviewed representative mobile/desktop renders for F-017 default, F-047 default/large text, Order Problem default/large text and Order Problem Status default/large text. Layout, CTA hierarchy, trust copy and no-refund boundary were visually checked.

Chrome headless intermittently captured partial first paint for local brand/text. Mobile files were re-rendered by screen, `PaintHolding` was disabled in the renderer, and affected large-text evidence was re-rendered and re-inspected. Final representative files show complete brand imagery and glyphs.

## Remaining human gate

A named human must compare every rendered state with its Screen Requirement, test keyboard/screen-reader behavior and approve or reject. Until then all manifests and visual trace rows remain pending, provisional IDs remain provisional and no visual baseline may be created.
