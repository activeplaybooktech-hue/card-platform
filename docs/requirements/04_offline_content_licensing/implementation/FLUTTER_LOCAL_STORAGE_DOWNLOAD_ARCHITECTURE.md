# Flutter Local Storage and Download Architecture

- Status: `PLANNING_BASELINE_APPROVED`
- Production package selection: `[ARCHITECTURE DECISION REQUIRED]`
- Platform adapter authority: `CR-OCL-IMP-008`

## Component boundaries

```text
Parent F-026 View Model
        |
        v
Download Coordinator ----> Background Transfer Port
        |                          |
        v                          v
Download Registry           Platform Scheduler Adapter
        |
        v
Staging Store -> Integrity Verifier -> Immutable Generation Store
                                           |
                                           v
                                Atomic InstalledPack Registry
                                           |
                                 SessionContentLease
                                           |
                                           v
                                    Child Runtime snapshot
```

The UI observes projections and issues intents. It does not mutate state files, resolve entitlement or choose a recalled target.

## Local storage zones

| Zone | Contents | Required protection |
|---|---|---|
| Metadata database | Jobs, parts, ranges, reservations, slots, generations, receipts, plans, leases and outbox | Versioned schema, transactions, crash recovery |
| Staging root | Partial and downloaded target objects | Sandboxed path, exact lineage, never visible to Child Runtime |
| Immutable generation root | Verified per-pack generations | Read-only after verification, exact manifest/file-set digest |
| Quarantine | Invalid target metadata and bounded evidence | Never active; byte retention follows incident policy |
| Secure credential store | Offline License handle/token and protected trusted-time state | Platform protected, excluded from logs/backups unless approved |
| Signed trust store | Public trust bundle and recall/revocation projections | Signature and monotonic replacement checks |
| Pending outbox | Minimal acknowledgements and telemetry | Bounded, idempotent replay, no child PII |

No task may choose a database, keystore or filesystem package without the platform ADR. Ports must allow Android and iOS adapters to produce the same domain outcomes.

## Local records

- `DownloadJob`, `DownloadPart`, verified ranges and `DownloadReceipt`.
- `StorageReservation` and versioned `CacheEvictionPlan`.
- `IntegrityVerification` receipt.
- `InstalledPack` slot and immutable `InstalledPackVersion`.
- `PackActivationRecord`, update plan and rollback record.
- Offline License metadata/secure-store handle, trusted-time observation and trust-bundle version.
- Recall/revocation projection and device reconciliation checkpoint.
- `SessionContentLease`.
- Pending event/acknowledgement outbox.

## Atomic activation

1. Materialize target only under staging.
2. Verify manifest, release/pack/generation identity, compatibility, signature, path, size and every required checksum.
3. Persist immutable verification receipt.
4. Revalidate license/evaluation, recall/revocation, minimum-safe-version and session guards.
5. Commit expected-version active pointer and `PackActivationRecord` atomically.
6. Expose the new generation only after durable commit.
7. Replay server acknowledgement independently and idempotently.

Crash before commit preserves the old pointer. Crash after commit resolves exactly the new complete generation. Pointer/receipt disagreement fails closed; it does not speculate or expose both.

## Download and resume

- One active transport job per device; additional eligible jobs queue deterministically.
- Exact HTTP Range resume requires unchanged job lineage, manifest digest, immutable object identity/version or approved ETag contract, normalized path, declared size, expected SHA-256 and non-overlapping verified ranges.
- Expired reference refresh preserves the job and verified unrelated assets.
- Identity mismatch discards only the affected partial object.
- Cancel is terminal. Pause/resume is version-checked and idempotent.
- Metered confirmation is required per new intent; the same unchanged intent may resume without a new prompt.
- `DOWNLOADED` creates only a transport receipt.

## Background behavior

Background work continues only where the platform permits it. OS restriction maps to `WAITING_FOR_PERMISSION` or the applicable explicit waiting state. It is not a fake error or success. Reboot/app termination recovery reads the local registry before restarting transfer.

The package defines no fixed retry count, chunk size, timeout, concurrency beyond the approved one-active-job rule, or SLA. Those values require measurements.

## Storage and eviction

Reservation considers payload, staging, verification/index overhead, active generation and one required LKG. Free space is rechecked before materialization and activation. Automatic eviction is off. Active, session-pinned and required LKG content cannot be removed. Manual cleanup uses a versioned deterministic plan and adult confirmation.

## Runtime boundary

Child Runtime receives only:

- `ACTIVE_USABLE`;
- `SAFE_FALLBACK`; or
- `SAFE_STOP_REQUIRED`.

It never receives raw signature, checksum, license, storage, network or provider errors. It never opens staging or partial paths, never calls a generative AI/provider, never autoplays, and always reaches `SCREEN_HANDOFF`.
