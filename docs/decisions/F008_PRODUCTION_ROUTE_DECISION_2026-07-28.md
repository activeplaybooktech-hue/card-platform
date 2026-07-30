# F-008 production route decision — 2026-07-28

- Status: `APPROVED`
- Decision: `OD-075`
- Approval authority: `Product/UX Owner`
- Approval evidence: direct user request to complete F-008 production,
  including the Core API adapter and route after successful creation.
- Visual approval: not included; all 40 existing candidates remain
  `PENDING_HUMAN_REVIEW`.

## Approved route

- Canonical route: `/household-creation`.
- Entry from the data explanation surface remains `F-007 → F-008`.
- A `201` response with a valid `family_id` changes F-008 to `SUCCESS` but
  does not navigate automatically.
- The existing `Tiếp tục` action on `SUCCESS` navigates to the Parent shell at
  `/parent`.
- Back returns to `/data-transparency`; an expired adult session returns to
  `/adult-entry`.

## Production command boundary

- F-008 calls `POST /v1/families` through the provider-neutral
  `ap_networking` client.
- The request body contains only the released optional `display_name`.
- Bearer authentication, correlation and idempotency headers are mandatory.
- Missing session credentials, invalid runtime configuration, transport
  failures and malformed responses fail closed and never imply a committed
  Household.
- The production Identity slice remains responsible for supplying the opaque
  bearer credential through `ApBearerTokenProvider`; no token is placed in
  source, public runtime configuration, telemetry or logs.
