# Offline License Implementation Plan

OfflineLicense is a signed bounded delivery authorization. It is never OwnershipRight and never creates a new entitlement source.

| Task ID | Slice | Planned outcome |
|---|---|---|
| `TASK-OE-OFF-001` | Signing and artifact contract | Approved algorithm/key registry, key ID/version, signed canonical claims and rotation/retirement verification |
| `TASK-OE-OFF-002` | Issue/refresh/revoke/expiry | Eligibility snapshot, source-specific TTL, max five active licensed devices per adult/source, monotonic auth/revoke versions |
| `TASK-OE-OFF-003` | Flutter verification/reconnect | Local signature/expiry/scope/version checks, tamper/clock handling and privacy-safe online recovery without new UI scope |
| `TASK-OE-OFF-004` | Lineage/replacement/reconciliation | Replacement links, old-artifact revoke, artifact/status endpoints, event projection and reconciliation |
| `TASK-OE-OFF-005` | Security/operability evidence | Key-unavailable fail-closed, clock-skew matrix, stale membership/device/source, recall and source-expiry tests |

## Approved limits

- Owned-owner source: maximum 30 days.
- Household-shared source: maximum 14 days.
- Subscription source: maximum 7 days.
- Temporary/safety-sensitive scope: maximum 72 hours and may be shorter/online-only.
- Maximum five active offline-licensed devices per adult/source.
- No new OfflineLicense is issued during Subscription grace.

These values are server-side versioned policy. Clients do not invent, extend or display them as authority.

## Verification order

1. Parse bounded artifact without trusting claims.
2. Resolve approved key ID/version and verify signature.
3. Check product/resource/source/capability and device/member/Household/ChildProfile scope.
4. Check issued-at/not-before/expiry with approved clock-skew policy.
5. Check cached monotonic policy, authorization and revocation versions.
6. Deny the affected offline capability on failure and offer safe online revalidation.
7. Never revoke OwnershipRight solely because the clock or artifact is invalid.

## UI boundary

`TASK-OE-OFF-003` may implement headless verification and the already-approved `OFFLINE` states of P0 screens. Any new Phase-2 offline-license management screen is blocked by `CR-OE-IMP-003`.
