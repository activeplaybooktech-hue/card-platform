# CR-OCL-IMP-008 — Platform Adapters and Root-Trust Boundary

- Status: `OPEN_REQUIRES_MOBILE_SECURITY_ARCHITECTURE_DECISION`
- Priority: `P0_IMPLEMENTATION_BLOCKER_FOR_DEVICE_SECURITY`
- Owners: Mobile Architecture; Security Architecture; Privacy; Release
- Requirement change: `NONE_REQUESTED`

## Gap

The functional baseline defines crash, storage, trusted-time, background and trust-bundle outcomes but intentionally does not select:

- local database and transaction primitive;
- filesystem atomicity strategy;
- secure credential/rollback-resistant time storage;
- Android/iOS background scheduler adapter;
- public root-trust bootstrap/update mechanism;
- production KMS/HSM or key custody.

## Requested decision

Approve platform-neutral ports and platform-specific capability evidence. The decision must state how each platform achieves equivalent atomic pointer/receipt outcomes, secure token handling, rollback-resistant observation, sandbox confinement and monotonic trust-bundle replacement.

## Explicit exclusions

This CR does not authorize a storage/CDN provider, production signing key, KMS/HSM integration, rooted-device denial policy, invented minimum-device model or numeric SLA.

## Acceptance

Crash-before/after commit tests, reboot recovery, secure-store redaction, background restriction states, trust rollback defense and unsupported-capability fail-closed behavior pass on supported test tiers.
