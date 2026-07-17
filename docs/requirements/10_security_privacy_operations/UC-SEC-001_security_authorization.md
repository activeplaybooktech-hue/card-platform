# UC-SEC-001 — Security authorization, service identity, RLS and audit

- Status: `REQUIREMENT_APPROVED`
- Baseline: `IH-SEC-1.0.0`
- Priority: `P0 FOUNDATION`
- Primary actors: `R-SECURITY`, `R-PLATFORM`, every authenticated adult role and allowlisted service identity
- Rules: `BR-SEC-001..006`, `BR-OBS-001..002`
- Decisions: `OD-065..067`, `ODG-010`, `ODG-013`

## Goal and scope

Authorize every query and command at the backend, isolate Household and child data with RLS defense-in-depth, give each service a least-privilege identity and write mandatory audit/outbox evidence. This requirement does not authorize direct business PostgREST reads/writes, shared service credentials, agent approvals or policy changes without review.

## Preconditions and trigger

A request reaches the Core API with an adult or operator identity, or an allowlisted service identity. Commands also carry `Idempotency-Key` and `X-Correlation-ID`; resource-changing commands carry an expected version where defined.

## Main flow

1. Authenticate the identity and reject revoked/expired sessions.
2. Resolve canonical actor, active membership, Household/child scope and policy version.
3. Match the command in the canonical command-permission matrix; unknown entries deny.
4. Enforce recent-auth, ownership, resource version and separation-of-duties guards.
5. Execute the business change with mandatory audit and outbox writes in one transaction.
6. Return the correlation ID and a minimal permitted projection.

Break-glass follows its separate dual-control grant workflow and cannot broaden prohibited command classes.

## Alternative and exception flows

Read-only actors receive only their approved projection. Stale versions, revoked memberships, cross-Household identifiers, forged role claims, missing policy entries, audit failure and expired break-glass grants fail closed. A denial never confirms that another Household/resource exists.

## Data, transaction and privacy

Authorization reads actor ID, role, membership status/scope, policy version, authentication time, authorization version and resource version. Audit stores opaque IDs and allowlisted before/after values, never OTP, invite token, refresh token, raw child profile, precise location or provider secret. Corrections append new audit evidence; normal application identities cannot update/delete audit rows.

## RLS and service identities

RLS is enabled on every exposed Identity/Household table. Client policies are scoped reads only; all business writes go through Core API transactions. `CORE_API_IDENTITY` and `OUTBOX_PUBLISHER` have separate database grants. Mobile/web clients never receive service-role credentials.

## State and error contract

Authorization decisions are `ALLOW`, `DENY` or `LIMITED` with a named resource guard; absence means `DENY`. Errors include `SERVICE_PERMISSION_DENIED`, `AUTH_RECENT_LOGIN_REQUIRED`, `SESSION_REVOKED`, `STALE_RESOURCE_VERSION`, `IDEMPOTENCY_KEY_REUSED` and `AUDIT_WRITE_FAILED`.

## Idempotency, concurrency and audit

Identical command replays return the committed outcome. Conflicting reuse fails. Authorization version is monotonic; after revocation commits, a stale refresh/offline grant cannot win. The audit record includes actor, command, decision, policy version, resource, outcome, reason, idempotency reference and correlation ID.

## Operational sequence

```mermaid
sequenceDiagram
  participant Client
  participant API as Core API
  participant Policy as Versioned policy
  participant DB as PostgreSQL/RLS
  participant Outbox
  Client->>API: request + identity + correlation
  API->>Policy: actor + command + resource + versions
  Policy-->>API: ALLOW/LIMITED/DENY + guard + version
  alt allowed and guards pass
    API->>DB: business + audit + outbox transaction
    DB-->>API: committed projection
    API-->>Client: result + correlation ID
    Outbox-->>Outbox: retryable idempotent delivery
  else denied or mandatory evidence fails
    API-->>Client: catalogue error; no partial effect
  end
```

## Acceptance and traceability

Acceptance source: `tests/acceptance/10_security_privacy_operations/UC-SEC-001_security_authorization.feature`. Command authority: `operations/Identity_Household_Command_Permission_Matrix.csv`. Dependency contract: `operations/Identity_Household_Security_Dependency_Contract.md`. ADR: `docs/adr/ADR-001-identity-household-authorization-boundary.md`.

### Definition of Ready

The actor catalogue, command matrix, error/state contracts, migration and RLS policy are versioned and reviewed.

### Definition of Done

Every command has positive and denial tests; cross-Household, revoked-member/session, stale-version, service-identity, agent and break-glass negative tests pass; audit/outbox failures leave no partial business effect.
