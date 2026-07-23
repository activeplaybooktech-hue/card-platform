# Offline License Model

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED`
- Authorization owner: `MOD-ENT`
- Artifact delivery/validation consumers: `MOD-PACK`, Family Runtime

## Boundary

OfflineLicense is a signed, derived authorization credential. It is not:

- `OwnershipRight`;
- `HouseholdAccessGrant`;
- an entitlement source;
- a signed download URL;
- an Installed Pack;
- evidence that pack integrity passed.

## Logical claims

| Claim | Requirement | Classification |
|---|---|---|
| `license_id`, `lineage_id` | Opaque stable references | Confidential |
| `subject_scope_ref` | Pseudonymous adult/Household/member scope | Restricted pseudonymous |
| `device_ref` | Opaque registered-device binding | Restricted pseudonymous |
| `source_ref/category` | Effective entitlement source explanation category | Confidential |
| `pack_release_scope` | Exact pack/release/capability scope | Internal/confidential |
| `issued_at`, `expires_at` | Server-derived | Confidential |
| `policy_version` | Exact policy version | Internal |
| `authorization_version` | Monotonic IAM version | Internal |
| `revocation_version` | Monotonic entitlement/safety version | Internal |
| `audience`, `issuer`, `key_id`, `schema_version` | Verification controls | Internal |
| signature | Verifiable artifact; raw token not logged | Secret-bearing credential |

Forbidden: child nickname/history, exact birth data, owner contact, payment data, activation secret, precise location, unrestricted device fingerprint or raw risk evidence.

## Evaluation

```text
EffectiveEntitlementDecision(ALLOW)
  AND membership/child/device scope valid
  AND pack/release compatible
  AND current recall/revocation version
  -> issue/refresh OfflineLicense
```

License issuance does not mutate ownership or grant. Refresh re-resolves authoritative sources; it does not copy prior allow blindly.

## Time model

- `issued_at` and `expires_at` are server-derived.
- Device wall clock is one signal only.
- Device stores last securely observed server/evaluation time per lineage.
- Clock rollback cannot extend validity.
- Monotonic elapsed time may support same-boot/bounded evaluation but is not universal trusted time.
- Conflicting/insufficient evidence enters `REFRESH_REQUIRED` or approved safe degraded behavior.

P0 trusted-time behavior is signed by `OCL-OD-003`: server-derived claims plus rollback-resistant last securely observed time; monotonic elapsed time is same-boot evidence only. Conflicting or insufficient evidence enters `REFRESH_REQUIRED`, blocks a new affected start and preserves pack bytes and the active session subject to the recall severity matrix. Existing approved source/risk TTL policy is inherited unchanged.

## Revocation

- Device/member/grant/source/recall effects publish monotonic version.
- Stale refresh cannot supersede a committed newer revoke.
- Offline revoke is not claimed effective before device observes it.
- On reconnect, the device reconciles version before starting new affected capability.
- Recall applies exact scope and does not delete ownership provenance.

## Copy/replay defense

- Exact device and audience binding.
- Signed claims and trusted-key/version verification.
- Replay-safe lineage and replacement version.
- No use of local file possession as authorization.
- Copied token on another device fails `OFFLINE_LICENSE_DEVICE_MISMATCH`.
