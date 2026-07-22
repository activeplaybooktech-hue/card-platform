# Catalogue, Order & Payment — Visual Batch B Review

## 1. Review status

| Field | Value |
|---|---|
| Scope | `F-014` Cart; `F-015` Checkout; `F-016` Payment Result |
| Review date | 2026-07-21 |
| Automated/source review | `PASS_WITH_OWNER_BLOCKERS` |
| Human visual approval | `PENDING` |
| Visual regression baseline | `NOT_CREATED` |
| Production implementation | Out of scope |

This record is evidence of source, render, accessibility and trust checks. It is not human visual approval and does not authorize a visual regression baseline.

## 2. Source and render evidence

- Runnable source: `prototypes/catalogue-order-payment/index.html`, `prototype.js`, `styles.css` and deterministic `fixture.json`.
- Render entry point: `prototypes/catalogue-order-payment/render-batch-b.cjs` using the shared Chrome-headless renderer.
- Render method: `STATIC_HTML_CHROME_HEADLESS`.
- Viewports: `390x844` and `1440x1024`, device scale factor 1.
- Output: 68 PNG files under `design/screens/catalogue-order-payment/F-014`, `F-015` and `F-016`.
- Language gate: 68/68 rendered files passed; no internal schema, ticket, API, backend, state or trace marker appears in user-facing copy.
- Brand: the supplied horizontal Active Playbook asset is referenced without alteration.

The renderer evaluates 45 required state rows: 36 are `APPLICABLE`, 9 are `NOT APPLICABLE`. Of the 36 applicable rows, 34 are renderable and two are deliberately blocked by unresolved Owner Decisions. Each renderable row has both required viewports: `34 × 2 = 68` PNG files.

## 3. Owner Decision stop condition

`F-015/SUCCESS` and `F-015/CONFIRMATION` remain `RENDER_BLOCKED_OWNER_DECISION`. They require approved current price, taxes, delivery fees and Legal terms before a truthful final confirmation or Order-created moment can be shown. Their manifest rows have no screenshot references, and no PNG was created for either state.

The runnable prototype contains only a fail-closed explanatory source for these two routes and declares them not ready for visual review. No price, provider, payment method, invoice rule, shipping SLA or Legal wording was invented.

## 4. Trust and ethical-commerce review

### F-014 — Cart

- States that Cart does not create ownership, an Order, payment or reservation.
- Uses no fake price or availability value.
- Keeps quantity/removal actions reversible and gives a clear empty/offline/session-expired path.
- Contains no refund CTA or promise.

### F-015 — Checkout

- Requires adult identity, an authorized place of use, delivery information when physical goods exist, a server-confirmed total and confirmed purchase information before Order creation.
- The final CTA remains disabled in all rendered states because the current total and terms are not approved.
- Client copy does not imply that the browser chooses the final amount.
- No payment provider or payment method is preselected.

### F-016 — Payment Result

- Treats a browser return as a pending fact, not proof of payment.
- Directs verification through system/provider-confirmed backend status without naming a provider.
- Unknown/pending messaging explicitly avoids pressure to pay again.
- Verified payment is shown separately from digital fulfillment, physical fulfillment and ownership/entitlement provisioning.
- Contains no raw card-data surface, refund CTA or direct entitlement action.

### Child-safety boundary

All three screens belong to adult Commerce/Trust context. No commerce, paywall, price, urgency or payment action is introduced into Child Play Mode.

## 5. Accessibility review

Automated and source review passed for:

- semantic headings, landmarks and actionable controls;
- visible focus styles and minimum control height;
- user-understandable Vietnamese labels and accessible names;
- disabled controls that also explain what is missing;
- responsive reflow at both required viewports;
- `REDUCED_MOTION` variants with non-essential animation removed;
- `LARGE_TEXT` variants without horizontal clipping after frame-settle verification;
- status communication that does not rely on color alone.

Manual keyboard traversal, screen-reader announcement order, zoom and assistive-technology review remain `PENDING HUMAN REVIEW`.

## 6. Representative visual inspection

Representative source-derived images were inspected for:

- `F-014/DEFAULT` at `390x844`;
- `F-015/LARGE_TEXT` at `390x844`;
- `F-015/DEFAULT` at `1440x1024`;
- `F-016/SUCCESS` at `390x844`;
- `F-016/LARGE_TEXT` at `390x844`.

The final representative renders show complete brand imagery and Vietnamese glyphs, no horizontal clipping, clear CTA hierarchy and no fabricated commercial fact. A longer frame-settle budget was retained in the renderer after detecting and correcting intermittent partial Chrome-headless paint in two late mobile captures.

## 7. Human review gate

A named human reviewer must still compare every applicable rendered state with its Functional Screen Requirement and record approval or requested changes. Until then:

- every manifest keeps `human_visual_approval.status = PENDING`;
- traceability uses `PENDING_HUMAN_REVIEW` for rendered states;
- the two Checkout blockers remain `BLOCKED`;
- no image may become a visual regression baseline.
