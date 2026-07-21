# UC-SEC-001 dependency contract for Identity & Household

- Contract version: `IH-SEC-1.0.0`
- Status: `APPROVED`
- Approved by: `Product/Security/UX Owner via task directive`
- Approved at: `2026-07-17`
- Applies to: `UC-FAM-001`, `UC-FAM-002`, `UC-FAM-003`
- Decisions: `OD-065`, `OD-066`, `OD-067`, `ODG-010`, `ODG-013`

## Enforcement boundary

All Identity/Household queries and commands use the Core API. The v1 family client may use Supabase Auth to obtain an adult session, but it has no direct PostgREST access to business schemas. Command authorization is evaluated in the Core API from a versioned policy, authenticated actor, active membership, resource scope, recent-auth timestamp and resource/authorization version. Missing or unknown mappings are denied.

RLS stays enabled and forced as defense-in-depth. `anon` and `authenticated` receive no business-table read or write policy/privilege; approved projections are returned only by Core API after command/query authorization. A UI control being visible, hidden or disabled never grants permission.

## Policy implementation

Version 1 uses a code-native policy registry in the Core API plus the canonical command matrix. No external policy engine is selected. A policy change is versioned, reviewed and audited; it cannot be changed by an AI Agent. The effective policy version is attached to authorization decisions and audit records.

## Service identities

`CORE_API_IDENTITY` may execute only allowlisted database functions/transactions required by the command. `OUTBOX_PUBLISHER` may read unpublished outbox rows and mark delivery metadata only. Mobile/web clients never receive service-role credentials. Support and security operators call separate Core API workflows and do not gain direct table access.

## Break-glass

A break-glass grant requires an authenticated `R-SECURITY` requester and an independent `R-PLATFORM` approver, a ticket, reason, exact command/resource scope and a maximum lifetime of 30 minutes. Activation and every use emit an alert and append audit evidence; expiry is automatic. Break-glass cannot approve or publish content/releases, grant ownership, weaken RLS, disable signatures or bypass child-data minimization.

## Failure contract

Unknown actor, missing permission, stale authorization version, revoked membership/session or unavailable mandatory audit fails closed. Denials use the Error Catalogue without disclosing another household or account. A successful business commit includes its audit and outbox writes in the same transaction.

## Required verification

- Positive tests for every `ALLOW` command and its resource guard.
- Negative tests for every `DENY`, `LIMITED` boundary, cross-household access and revoked membership/session.
- Agent tests proving it cannot approve, pass, publish or grant rights.
- RLS tests proving no direct client write and no cross-household/child-scope leak.
- Break-glass tests for dual approval, expiry, scope, alert and prohibited commands.
