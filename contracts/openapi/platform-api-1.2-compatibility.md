# Platform API 1.2.0 compatibility analysis

- Previous contract: `contracts/openapi/platform-api-1.1.yaml`
- New contract: `contracts/openapi/platform-api-1.2.yaml`
- Release date: `2026-07-29`
- Scope: completion of the approved Identity/Household production boundary
- Compatibility result: `ADDITIVE`

## Additive operations

- Household directory with minimal member names and masked pending invitations.
- Household-level ChildProfile collection filtered by backend authorization.
- In-app `NEW_DEVICE` security-alert projection and acknowledge command.
- Adult-account accessibility/data-saver preference read/save.
- Shared Household Device Mode read, enable, enter/exit Parent Mode and disable.

The released 1.1 document is not edited. Existing operation IDs, request
fields and response requirements remain intact.

## Additive projection fields

The 1.2 `FamilyMember` schema permits `display_name` and `FamilyInvite` permits
`masked_recipient`. They are optional to preserve compatibility with persisted
1.1 command receipts. The 1.2 directory operation is the authoritative complete
F-037 projection and validates the fields it needs at runtime.

## Command and security boundary

Every new POST requires `Idempotency-Key` and `X-Correlation-ID`. Writes use
expected resource versions. ChildProfile, member and invitation collections are
scoped at the Core API; no PostgREST client grant is introduced.

Shared mode is unavailable offline for commands. A client may continue only
when the response contains a still-valid opaque authorization artifact; absence
means fail closed. The API does not claim remote erase of an offline device.
Disabling shared mode adds the purpose-bound `SHARED_DEVICE_DISABLE` step-up
intent. This is an additive enum value in 1.2; 1.1 clients neither send nor
interpret it.

F-044 is in-app only. No push/email/SMS delivery contract, provider token or
precise location is added. F-051 does not represent operating-system
notification permission or optional analytics consent.

## Rollout and rollback

1. Apply the expand-only database migration and RLS policies.
2. Deploy 1.2 handlers disabled, run contract/integration/RLS negative tests,
   then enable 1.2 routing for a declared 1.2 client.
3. Keep 1.1 validation and handlers available during the migration window.
4. On rollback, disable 1.2 routes. Do not delete committed audit/outbox rows or
   reinterpret 1.2 state as 1.1 data.
5. Physical table removal requires a separately reviewed forward-fix migration
   after retention and client-usage review.
