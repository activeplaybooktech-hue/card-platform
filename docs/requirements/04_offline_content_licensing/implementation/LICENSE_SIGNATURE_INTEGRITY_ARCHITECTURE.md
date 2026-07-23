# License, Signature and Integrity Architecture

- Status: `PLANNING_BASELINE_APPROVED`
- Production signing key: `NOT_CREATED`
- Provider/KMS/HSM selection: `NOT_DECIDED`
- Root-trust distribution: `CR-OCL-IMP-008`

## Authority boundaries

| Concern | Authority | Consumer |
|---|---|---|
| Effective Entitlement Decision | `MOD-ENT` resolver | Offline License service |
| Offline License issue/refresh/revoke | `MOD-ENT` authorization and signing boundary | Family Runtime and `MOD-PACK` |
| Published Release | `MOD-RELEASE` | Pack builder |
| Media metadata/master | `MOD-MEDIA` | Pack builder and verifier |
| Released Linker projection | `MOD-LINKER` | Pack builder and offline runtime |
| Offline Pack Manifest | `MOD-PACK` build output | Device verifier |
| Signing-key/trust metadata | `R-SECURITY` dual-control workflow | Builder signer port and device verifier |
| Recall severity/scope | `MOD-SAFETY` | Entitlement, distribution and device runtime |

Offline Content never creates `OwnershipRight`, never resolves Effective Entitlement and never treats file possession as authorization.

## Offline License

Required claim categories are opaque license/lineage, subject scope, exact registered device, source/category, exact pack/release/capability scope, server-derived issue/expiry, policy/authorization/revocation versions, audience, issuer, key and schema version.

Forbidden claims include child nickname/history/birth data, owner contact, payment data, activation secret, precise location, unrestricted fingerprint and raw risk evidence.

Issue and refresh require a current `ALLOW` Effective Entitlement Decision. Refresh re-resolves sources and cannot copy a stale allow. A newer revoke/recall always wins a race.

## Trusted time

- `issued_at` and `expires_at` are server-derived.
- Last securely observed server/evaluation time is stored per lineage using a rollback-resistant platform mechanism selected by ADR.
- Monotonic elapsed time is same-boot evidence only.
- Device wall clock rollback or forward jump cannot extend validity.
- Conflicting/insufficient evidence enters `REFRESH_REQUIRED`, blocks a new affected start and preserves bytes and the current session subject to recall severity.
- RFC 3161 is not a dependency without a future decision.

## Manifest signing profile

- Ed25519.
- RFC 8785 canonical JSON.
- Signature value excluded from signing input.
- Explicit `schema_version`, `algorithm`, `key_id` and signature value.
- SHA-256 manifest, file and file-set identities.
- Unsupported required semantics fail closed.
- Golden deterministic vectors are mandatory.

Pack signing and Offline License signing are distinct audiences/contracts even if a future Security architecture uses related infrastructure. No task may assume key reuse.

## Verification order

1. Read a bounded manifest document.
2. Reject duplicate/ambiguous keys and unsupported required semantics.
3. Verify schema and canonicalization profile.
4. Resolve trusted key/version and verify signature.
5. Only then trust pack/release/compatibility and asset descriptors.
6. Normalize paths and reject absolute, traversal, alternate separator, reserved and duplicate normalized paths.
7. Validate declared asset count, size and SHA-256 for every required asset.
8. Reject missing, ambiguous or unauthorized executable/plugin behavior.
9. Persist an immutable receipt bound to manifest/file-set digest, release, pack/generation, verifier/key/schema versions and result.
10. Quarantine any failed target; keep active/LKG unchanged.

## Key lifecycle and compromise

```text
PROPOSED -> APPROVED -> ACTIVE -> VERIFY_ONLY -> RETIRED
     |          |          |            |
     +----------+----------+------------+-> COMPROMISED
```

Proposer and approver differ. Activation, retirement and compromise require dual control and audit. A non-compromised old key remains verify-only while a supported installed pack needs it. Compromise bypasses overlap, opens an Integrity Incident, performs exact impact analysis and drives supersede/recall/revoke/reconciliation.

An Agent cannot approve, activate, retire, compromise, publish, revoke or recall.

## Recall and runtime decision order

```text
effective exact-scope safety recall/block
> current revocation/authorization version
> valid Offline License allow
> cached Effective Entitlement allow
> InstalledPack ACTIVE
> bytes present
```

The device applies only the highest securely observed signed version. It does not claim an unseen offline revocation was immediate. On reconnect, reconciliation precedes a new affected start. An active session follows `CRITICAL_IMMEDIATE`, `HIGH_SAFE_BOUNDARY` or `STANDARD_BLOCK_NEXT_START` without deleting ownership provenance or in-use bytes.
