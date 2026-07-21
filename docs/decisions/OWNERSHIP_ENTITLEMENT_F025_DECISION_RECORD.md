# F-025 Ownership & Entitlement Decision Record

- Decision package: `F-025`
- Decision authority: Product Owner via direct task directive
- Decision date: `2026-07-20`
- Status: `APPROVED`
- Human visual approval: `PENDING`

## Approved decisions

### OD-014 — Consumer ownership principal

`PersonAccount` is the consumer ownership principal. `OwnershipRight` belongs to an adult `PersonAccount`; `Household`, `HouseholdMembership`, `HouseholdAccessGrant`, `Device` and `ChildProfile` are not ownership principals.

This decision does not define B2B, school or organization ownership. Those contexts require a separate approved model and must not be inferred from the consumer baseline.

### OE-ODG-003 — Active household grant cardinality

Each `OwnershipRight` may have at most one active `HouseholdAccessGrant` at a time. The system must not silently auto-grant household access.

An initial household grant may be committed atomically with a claim only after the authenticated adult owner explicitly confirms an eligible target `Household`. Without that confirmation, the claim creates or returns the `OwnershipRight` only. Replacing an active grant is a controlled revoke/replace operation; it does not transfer ownership.

### OE-ODG-009 — Effective entitlement merge

The resolver uses a source-specific merge matrix. It evaluates active sources independently, combines their allowed capabilities within the applicable adult member, device and `ChildProfile` scopes, and preserves explainable source provenance.

An explicit safety or recall deny overrides only the exact resource or capability in its approved scope. Expiry, suspension or removal of one source must not delete or suppress an independent active source. An unresolved conflict fails closed for the affected capability only; it must not revoke unrelated owned rights or access.

## Locked implications

- `PersonAccount` is different from `Household`.
- `OwnershipRight` is different from `HouseholdAccessGrant`.
- `HouseholdMembership` does not imply ownership.
- `ChildProfile` is not an authentication or ownership principal.
- Owned digital core survives subscription expiry.
- A household access change never silently changes the ownership holder.
- Every ownership and access-grant mutation requires append-only audit evidence.

## Still open and not decided here

This package does not decide B2B/school ownership, co-admin mutation authority, transfer eligibility, credential expiry, recent-auth TTL, offline-license TTL/device limits, dispute evidence, refund effects or support override authority.

## Delivery boundary

This record authorizes BA/UX documentation and deterministic F-025 visual evidence. It does not authorize production code, OpenAPI, migration, RLS, push, merge or a human-approved visual baseline.
