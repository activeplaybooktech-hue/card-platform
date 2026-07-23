# Download, Install & Update Model

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED`

## Separation of concerns

| Phase | Aggregate | Completion means | Does not mean |
|---|---|---|---|
| Intent | DownloadIntent | Authorization/network references prepared | Bytes downloaded |
| Transport | DownloadJob/Part | Declared bytes acquired | Pack verified/installed |
| Verification | IntegrityVerification | Manifest and all assets pass | Pack active |
| Installation | InstalledPackVersion | Immutable staged version materialized | Runtime switched |
| Activation | PackActivationRecord | Atomic active pointer committed | Ownership created |
| Update | PackUpdatePlan | Target lifecycle coordinated | Old version deleted |

## Download

- Intent is idempotent per actor/device/pack release/business intent.
- Access reference is short-lived transport authorization, not Offline License.
- Parts record exact byte range/object identity/digest state.
- Resume reuses only verified parts belonging to the exact manifest/job lineage.
- Expired URL refresh keeps job/part lineage; it does not restart verified bytes unnecessarily.
- Duplicate requests converge on one active job or return deterministic conflict.
- P0 permits one active transport Download Job per device; additional eligible jobs remain `QUEUED`.
- Network and OS background restrictions produce explicit waiting state.
- Logout/revoke/recall stops progression before install/activation after relevant newer version is observed.

## Storage reservation

Estimate includes payload, staging, verification/index overhead and required active/LKG retention. Reservation is advisory because free space can change; recheck before materialization and activation.

P0 has no hard-coded pack-count or byte quota. Storage admission uses current measurable space and protects one active plus one required LKG generation; one staging target may exist temporarily.

No implicit eviction of:

- active generation;
- session-pinned generation;
- required last-known-good;
- non-recoverable user content outside module sandbox.

## Verification

Order:

1. Parse bounded manifest.
2. Validate schema/version.
3. Validate signature against trusted key/version.
4. Validate release/pack identity and compatibility.
5. Normalize/validate every path before write/use.
6. Validate asset count and reject ambiguous duplicate normalized paths.
7. Validate each required asset size and checksum.
8. Reject missing assets; treat undeclared assets according to approved packaging policy.
9. Write immutable verification receipt.

## Atomic installation and activation

Target writes only to staging generation. It never modifies active generation in place.

Activation uses durable expected-version compare-and-swap:

```text
VERIFIED target
  + current authorization/safety/compatibility guards
  + no activation-blocking session condition
  -> atomic registry + active pointer + activation receipt commit
```

Crash before commit: old active remains. Crash after commit: recovery reads durable pointer/receipt and never presents both versions as partially active.

Recovery is deterministic:

1. no matching durable pointer/receipt commit -> target returns to `VERIFIED` and old pointer remains;
2. matching pointer and receipt commit -> target resolves `ACTIVE` and remote acknowledgement retries idempotently;
3. pointer/receipt disagreement -> no speculative repair; enter fail-closed recovery and preserve the last unambiguous safe pointer.

## Update

- Update plan pins source and target identities.
- Optional/required policy comes from approved server policy.
- Consumer P0 uses full immutable target generations; delta is not enabled.
- Download may occur while old pack is used.
- Activation is deferred until affected active sessions end or reach approved safe boundary.
- Failure preserves old active/LKG.
- Update needing a new license re-resolves Effective Entitlement.

## Removal

Removal is explicit and idempotent:

1. Validate not active/pinned/required LKG unless replacement/approved force path exists.
2. Remove local generation/cache only.
3. Preserve entitlement, ownership, activation ledger and audit.
4. Record removal receipt.
5. Restore means a new eligibility/download/install workflow, not resurrection of deleted authority.
