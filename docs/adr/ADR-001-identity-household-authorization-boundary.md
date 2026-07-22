# ADR-001: Identity/Household authorization boundary

- Status: `ACCEPTED`
- Date: `2026-07-17`
- Decision owners: `Product/Security/UX Owner via task directive`
- Related decisions: `OD-065`, `OD-066`, `OD-067`, `ODG-010`, `ODG-013`

## Context

Identity/Household needs one canonical command-permission model, immediate revocation and RLS defense without exposing business tables or a service-role credential to clients. The repository previously referenced UC-SEC-001 but had no detailed dependency contract.

## Decision

The Core API is the only business query/command boundary for the v1 client. Authorization uses a versioned code-native policy registry and `operations/Identity_Household_Command_Permission_Matrix.csv`, denies unknown mappings, and records the effective policy version. Supabase Auth may authenticate adults; business PostgREST access is not allowed. RLS remains enabled and forced, with no `anon`/`authenticated` policy or table privilege on Identity/Household business data; only least-privilege service identities receive explicit policies.

Break-glass uses independent Security and Platform approval, exact scope, a 30-minute maximum lifetime, alerting and append-only audit. It cannot bypass non-negotiable approval, publication, ownership, signature, child-data or RLS controls.

## Consequences

The first release does not depend on an external policy vendor. All commands require Core API enforcement and negative tests. Existing direct-write RLS policies must be removed by the Identity/Household policy migration. A future external policy engine or direct-data allowlist requires a new ADR and compatibility/security review.

## First-slice implementation mapping

The backend-only `TASK-IH-BE-001` implementation keeps provider integration behind a fail-closed registry. Provider adapters must use the Core API challenge ID as their idempotency key; the local synthetic adapter is enabled only by ignored local configuration, and no production provider/model identifier is present in domain logic.

The released `iam.auth_challenge` table also stores purpose-bound step-up and recovery state for this slice. Step-up moves atomically through `PENDING → VERIFIED → CONSUMED`; the high-risk command performs the final consumption while checking account binding, action digest and expiry. This avoids granting the service role read access to immutable audit data merely to detect replay. Recovery verification uses its challenge UUID as the recovery reference, then rotates profile authorization version and all active sessions in the same transaction as audit and outbox writes. A future dedicated recovery/factor workflow table is an additive migration and requires compatibility review; released migrations are not edited in place.

Local PostgreSQL role membership is isolated in `20260717005000_local_identity_runtime.sql`. Production login-role membership remains an infrastructure responsibility.

## Household-slice implementation mapping

`TASK-IH-BE-002` is implemented as a separate Core API `household` module. It reuses the validated adult bearer/session boundary, clock, HMAC digester and correlation contract from Identity, but owns its Household authorization, transaction and persistence port. This keeps provider authentication separate from Household role decisions while avoiding client-side or direct-PostgREST authorization.

The code-native `IH-SEC-1.0.0` evaluator permits Household creation only to an authenticated adult, reads only to an active Owner/Co-admin/Caregiver, and updates only to an active Owner/Co-admin with authentication no older than 15 minutes. The repository rechecks the active session and membership under the same database transaction as the resource/version guard. Quotas are loaded from the active `iam.authorization_policy`; absent or unknown policy versions fail closed.

Household creation commits `family.family`, the initial `ACCOUNT_OWNER` membership, mandatory audit, `HouseholdChanged.v1`, `MembershipChanged.v1` and idempotency completion atomically. Display-setting updates retain `authorization_version`, advance the aggregate `version` only on a real change and emit only `HouseholdChanged.v1`. Released OpenAPI, migrations, RLS policies and event schemas are unchanged; invite/member lifecycle and ChildProfile paths remain later slices.
