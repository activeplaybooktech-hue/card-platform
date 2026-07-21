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
