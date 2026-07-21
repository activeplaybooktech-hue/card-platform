# UC-ENT-001 / OE-SF-007 — Offline License lifecycle

## 1. Document metadata

- Status `APPROVED`; baseline `OWNERSHIP-ENTITLEMENT-1.0`; Phase 2; runtime/non-P0 visual implementation remains a separate task.

## 2. Capability ID

`CAP-06; CAP-08; CAP-11`.

## 3. Feature ID

`ENT-001; PACK-001` dependency.

## 4. Use Case ID

Canonical `UC-ENT-001`; Subflow `OE-SF-007`.

## 5. Module owner

`MOD-ENT` owns license authorization; `MOD-PACK` delivers signed pack artifacts; `MOD-IAM`, Release/Signing/KMS and Audit are dependencies.

## 6. Primary and secondary actors

Authorized adult/caregiver consumer, registered device, entitlement/license services and signing service. ChildProfile is scope only; Agent cannot issue/revoke.

## 7. Business goal

Cấp quyền offline có chữ ký, thời hạn và phạm vi rõ mà không biến device/cache thành ownership.

## 8. Trigger

Issue/download, refresh, expiring/expired, device/member/grant revoke, recall, clock/tamper signal or reconnect after expiry.

## 9. Preconditions

Effective entitlement active, membership/child/device scope valid, pack released/signed, policy and revocation versions current, device registration eligible.

## 10. Success postconditions

Signed OfflineLicense binds source/resource/device/scope/expiry/revocation version; audit/outbox commits; no ownership mutation.

## 11. Minimum guarantee on failure

No unsigned/stale license becomes active; current owned core remains; last-known-good pack is not corrupted; offline device is not falsely reported as revoked immediately.

## 12. In scope

Issue, activate, expiring, refresh, expire, revoke, replace, device/member/grant/recall effects, clock skew/tamper and reconnect.

## 13. Out of scope

Exact TTL/device/concurrency quotas, signing implementation/KMS, content pack download implementation, UI/visual and RLS/migration.

## 14. Main flow

1. Device requests license with authenticated adult/session and registered-device context.
2. Backend resolves effective entitlement and current policy/authorization/revocation versions.
3. Validate pack release/signature compatibility and requested ChildProfile scope.
4. Create versioned license claims and sign through allowlisted signing service.
5. Persist license reference/state, audit/outbox and idempotency outcome atomically.
6. Device verifies signature/claims before activation.
7. Refresh repeats authorization and replaces old license safely.

## 15. Alternative flows

License nears expiry; online refresh replaces it; device reconnects after expiry; another active source allows a new license; last-known-good pack remains usable only while license permits.

## 16. Exception flows

Expired/revoked device, membership/grant revoke, recall, stale version, invalid signature, clock skew/tamper, too-long offline, signing/audit failure and Agent issuance.

## 17. Business Rules

`BR-OFFLINE-001..012`, `BR-PACK-001..005`, `BR-ENT-004`, `BR-ENT-012..014`, `BR-GRANT-009..013`.

## 18. Field validations

Opaque license/device/source/pack/scope IDs; signed algorithm/key version; server-derived issued/expiry; monotonic revocation version; allowed audience/claims; no secret/PII.

## 19. Authorization

Core API validates adult/member/child/device scope; signing service only signs allowlisted claims; caregiver cannot expand scope; Agent/Support cannot issue direct license.

## 20. Recent-auth requirement

Ordinary refresh may use current authorized authentication; sensitive device registration and account recovery follow the signed Identity purpose/TTL mapping. The client cannot assert a completed step-up.

## 21. Rate limit and risk control

Issue/refresh/concurrent lease limits server-side; stale/replay/tamper signals audited; thresholds and customer action remain open.

## 22. Privacy

License contains minimal opaque claims; no child nickname, exact location, owner contact, payment data, activation secret or unrestricted device fingerprint.

## 23. Audit

Record actor/device/license/source/scope references, policy/authorization/revocation versions, expiry, signing key version and outcome; exclude raw signed token if unnecessary.

## 24. UI screens and states

Future Visual Batch C uses `F-026` and `F-042`; Phase 2 creates no screen/prototype/PNG and never claims offline revoke completed before device observes it.

## 25. Data read/write

Read entitlement sources, grant/membership/child/device and pack release; write logical OfflineLicense reference/state, ledger where rights change, audit/outbox/idempotency. No final schema.

## 26. Transaction boundary

License record/state, signing intent/result reference, audit/outbox and idempotency outcome commit consistently; unsigned output is never marked ACTIVE.

## 27. Locking

Serialize replacement/refresh by device-source-license lineage and expected version; exact storage mechanism deferred.

## 28. Idempotency

Issue/refresh replay returns same or safely replaced license reference; different scope with reused key conflicts; provider/signing retry does not duplicate active lineage.

## 29. Concurrency

Refresh/revoke/expire races use monotonic revocation version; stale refresh cannot supersede committed revoke.

## 30. API mapping

Missing license issue/status/download/refresh boundaries; existing pack endpoints and entitlement list do not supply signed license lifecycle.

## 31. Event mapping

Candidates: `OfflineLicenseIssued`, `OfflineLicenseExpiring`, `OfflineLicenseRevoked`, `OfflineLicenseReplaced`; schemas missing.

## 32. Error mapping

`OFFLINE_LICENSE_NOT_FOUND`, `OFFLINE_LICENSE_EXPIRED`, `OFFLINE_LICENSE_REVOKED`, `DEVICE_REVOKED`, `OFFLINE_LICENSE_STALE_VERSION`, `SIGNING_KEY_UNAVAILABLE`, `PACK_RECALLED`, `AUDIT_WRITE_FAILED`.

## 33. Recovery

Reconnect, refresh against current sources/versions, download replacement, keep safe cached data read-only where policy allows and explain when no offline authorization remains.

## 34. Telemetry

Allow state/outcome/expiry bucket/device class/signing-key version/correlation; prohibit exact device fingerprint, child data, license token and secret.

## 35. NFR

Cryptographic authenticity, bounded validity, monotonic revocation, deterministic replacement, offline-safe copy and no ownership mutation.

## 36. Gherkin scenarios

Planned Phase 6: issue/verify, refresh, expire, device/member/grant revoke, recall, stale refresh race, skew/tamper and reconnect recovery.

## 37. Negative-security scenarios

Forged signature, replay on another device, stale membership/grant version, expanded ChildProfile scope, Agent issuance and token/child-data logging.

## 38. Dependencies

Effective resolver, DeviceRegistration, signed pack/release, recall signal, signing/KMS service and Identity revocation.

## 39. Owner Decisions

`OD-016`, `OE-ODG-012` device limits, `OE-ODG-013` concurrent play, signing/owner module and clock/tamper actions.

## 40. Traceability

`CAP-06/CAP-08 → ENT-001/PACK-001 → UC-ENT-001/OE-SF-007 → BR-OFFLINE-* → OFFLINE_LICENSE → TR-OE-P2-007`.

## 41. Definition of Ready

Claims/scope/version/signature requirements and approved TTL/quota are explicit; values remain versioned server policy, not client constants.

## 42. Definition of Done

Offline authorization has validated Gherkin, cannot create ownership or beat expiry/revocation, and is ready for a separately approved runtime task.
