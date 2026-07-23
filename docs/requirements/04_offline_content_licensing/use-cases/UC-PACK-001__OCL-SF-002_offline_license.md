# UC-PACK-001 / OCL-SF-002 — Offline License Lifecycle

## 1. Metadata

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; TECHNICAL_REVIEW_PASSED; COMPATIBLE_WITH_APPROVED_OWNERSHIP_BASELINE`
- Supersedes: none; elaborates approved `OE-SF-007`.

## 2. Capability, Feature and Use Case ID

`CAP-06;CAP-08`; `ENT-001;PACK-001`; `UC-PACK-001/OCL-SF-002`.

## 3. Module owner

`MOD-ENT` owns authorization/license; `MOD-PACK` consumes the artifact.

## 4. Actors

Authorized adult/caregiver, registered device, entitlement/signing services. Agent, Support and ChildProfile cannot issue.

## 5. Goal

Issue and refresh minimal signed device/pack-scoped offline authorization without creating ownership.

## 6. Trigger

Initial request, expiry window, renewal/grant change, reconnect, revoke/recall or clock anomaly.

## 7. Preconditions

Valid EffectiveEntitlementDecision, membership/child/device scope, published compatible pack, current policy/auth/revocation versions.

## 8. Success postconditions

Signed license reference/state and audit/outbox commit consistently; device can verify exact claims.

## 9. Minimum guarantee on failure

No unsigned/stale/wrong-device license becomes active; ownership and current safe installed bytes remain.

## 10. Scope and out of scope

In: request, issue, activate, refresh, expiry, revoke, replace, copy/clock/reconnect. Out: setting TTL values, KMS implementation and database schema.

## 11. Main flow

1. Authenticate and bind current device/scope.
2. Resolve EffectiveEntitlementDecision.
3. Validate pack compatibility/release/recall.
4. Create minimal versioned claims.
5. Sign through allowlisted service.
6. Commit license reference, audit/outbox and idempotency.
7. Device verifies before use.

## 12. Alternative flows

Owned/subscription/shared source; multiple sources; renewal; grant change; expiring refresh; another source preserves access.

## 13. Exception flows

No entitlement, device/member revoke, expiry, invalid signature, copied token, stale revocation, clock skew, signing/audit failure.

## 14. Business Rules

`BR-OFFLIC-001..008`, `BR-RECALL-001..004`, `BR-OFFRUN-005..006`.

## 15. Field validation

See `Offline_License_Model.md`; opaque references, server time, allowed audience/key/schema, bounded scope and no forbidden child/payment/device data.

## 16. Authorization and recent auth

Core API/`MOD-ENT` performs scope resolution. Ordinary refresh uses current authorized session; device registration/recovery follows Identity purpose/TTL.

## 17. Device requirements

Eligible DeviceRegistration, trusted-key metadata, secure credential storage where platform supports and current authorization/revocation version.

## 18. Privacy

No child nickname/history, owner contact, payment detail, activation secret, precise location or unrestricted device fingerprint.

## 19. Audit

License/device/source/scope references, expiry bucket, policy/auth/revoke/key/schema versions and outcome; raw signed token excluded.

## 20. UI screens and states

Candidates `OCL-P-023..027`, `OCL-C-002`, `OCL-C-004`; Parent is Trust Layer, Child sees only safe projection.

## 21. Data read/write

Read entitlement sources, grants, membership/child/device, pack/release/recall. Write license lineage/reference/state, audit/outbox/idempotency.

## 22. Transaction boundary

License result reference, mandatory audit/outbox and idempotency commit; unsigned output is never `ACTIVE`.

## 23. Local atomicity

Device replaces active license lineage atomically; raw token is never temporarily treated as active before verification.

## 24. Idempotency

Same issue/refresh intent returns same committed outcome; different scope with reused key conflicts.

## 25. Concurrency

Refresh/revoke/expire races use monotonic version; stale refresh cannot supersede revoke/recall.

## 26. API mapping

`API-OCL-FAM-003..005`, `API-OCL-FAM-013`; gaps only.

## 27. Event mapping

`OfflineLicenseIssued/Refreshed/Expired/Revoked`, `DeviceContentAccessRevoked`.

## 28. Error and recovery

License/entitlement/device/revocation/time errors; reconnect, re-resolve, replace, Parent guidance; never delete ownership.

## 29. Telemetry

Outcome, expiry bucket, source category, device class, key/schema/revocation version; no token/child/fingerprint.

## 30. NFR

Measure issue/refresh latency, signature verification time, expiry correctness and reconnect convergence; no unapproved SLA.

## 31. Gherkin

`offline_license.feature` plus clock/copy/revoke cases in `security_negative.feature`.

## 32. Negative security

Forged signature, wrong audience/device, expanded child scope, stale version, Agent issuance, token logging and wall-clock rollback.

## 33. Dependencies

Approved Ownership resolver, IAM DeviceRegistration, signing trust, pack/release compatibility, Safety recall and Audit.

## 34. Owner Decisions

Inherited `OD-016`, `OE-ODG-012/013`; open `OCL-OD-003`, `OCL-OD-015..017`.

## 35. Traceability

`OCL-TR-002`; item coverage `OCL-REQ-017..OCL-REQ-038`; candidate API/event contracts remain gaps.

## 36. Definition of Ready

Claims, trusted-time profile, signing trust and source/version evaluation are approved/versioned.

## 37. Definition of Done

License cannot create ownership, expand scope, beat revoke/recall, rely solely on wall clock or activate an invalid pack.
