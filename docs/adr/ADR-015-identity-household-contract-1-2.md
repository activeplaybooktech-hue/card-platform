# ADR-015: Identity/Household contract 1.2

- Status: Accepted
- Date: 2026-07-29
- Decision authority: Owner directive in the implementation task; recorded as
  `OD-076`, `OD-077` and `OD-078`
- Supersedes: none
- Extends: ADR-001 and the released Platform API 1.1 contract

## Context

Platform API 1.1 intentionally omitted Shared Household Device Mode, the
F-044 in-app security-alert projection, F-051 account preferences, pending
invitation administration and a Household-level ChildProfile collection.
Family-member projections also exposed only opaque account identifiers, which
is not sufficient user-facing information for F-037/F-039/F-040.

The Owner authorized the conservative F-055 proposal and the production
contract work on 2026-07-29. The change must preserve the existing 1.1 wire
contract, child-data minimization, Core API authorization, RLS, audit and
transactional outbox boundaries.

## Decision

Publish additive `platform-api-1.2.yaml`; do not modify the released 1.1
contract in place.

1. Shared Household Device Mode is device- and Household-scoped. Only the
   active Owner configures or disables it. Every adult remains an independent
   authenticated principal. Parent Mode is purpose-gated and automatically
   locks after the server policy value of 300 seconds.
2. Offline configure, adult switch and disable commands are rejected and never
   queued. Continued offline use requires a server-issued, signed, bounded
   authorization artifact. The contract may omit that artifact; omission means
   no offline continuation and clients never invent or renew it.
3. F-044 v1 has one restrained taxonomy value, `NEW_DEVICE`, and the `IN_APP`
   channel only. Acknowledge changes only the read state. Push, email and SMS
   delivery remain outside this release.
4. F-051 stores adult-account preferences for text size, reduced motion,
   captions, language and data saver. Operating-system notification permission
   remains device-local. Optional analytics consent is not represented by this
   screen and remains off until OD-043/OD-070 are decided separately.
5. The Household directory returns minimal member display names and masked
   pending-invitation recipients. The ChildProfile collection returns only the
   released minimal profile fields and enforces caregiver scope server-side.
6. Commands use idempotency and correlation identifiers; transitions of an
   existing resource also use expected version. Domain data, audit and outbox
   records commit in one transaction.
7. Disabling shared mode additionally consumes a one-time
   `SHARED_DEVICE_DISABLE` step-up intent bound to the Owner and action.

## Authentication provider boundary

Supabase Auth remains the selected deployable adult identity provider for
email OTP and recovery verification behind the Core API registry. Recovery is
the same passwordless email-OTP ceremony (`type=email`); Supabase password-reset
recovery remains outside v1. After provider verification, Core API issues an
opaque bearer token and stores only its digest. Business routes accept only
that opaque token and do not accept a Supabase access token directly. The
adapter contains no provider identifier in domain models.

Supabase passkey support is documented as experimental as of 2026-07-29.
Therefore production passkey enrollment/sign-in remains fail-closed by default
and cannot be enabled merely by selecting the Supabase provider. Enabling it
requires an explicit risk flag, pinned client/API compatibility, relying-party
configuration and rollback/recovery verification. Email OTP remains the
production recovery path. No remote project, paid plan, trial or provider
account is created by this change.

## Compatibility

- Platform API 1.1 paths and schemas remain unchanged and deployable.
- 1.2 adds paths and optional projection fields; it does not reinterpret a 1.1
  field.
- New clients declare 1.2 and require command headers for every POST.
- Database rollout is expand-first. Rollback disables 1.2 routes and leaves
  committed audit/outbox history intact; tables are removed only after the
  migration window through a separately reviewed forward fix.

## Consequences

- F-037, F-040, F-044, F-051 and F-055 can use production Core API adapters.
- External notification delivery and optional product analytics remain
  intentionally unavailable.
- Passkey production remains a separately controlled provider-risk boundary,
  while email OTP and recovery can be deployed without direct client access to
  business data.
