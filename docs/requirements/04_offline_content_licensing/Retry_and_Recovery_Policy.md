# Offline Content & Licensing — Retry and Recovery Policy

## Status

- Baseline: `OFFLINE-CONTENT-LICENSING-1.0`
- Status: `PROVISIONAL_PRODUCT_OWNER_SIGNED`
- Applies to: Download, verification, activation, update, rollback, recall acknowledgement and device reconciliation.

## Command idempotency

- Every server `POST` command carries an idempotency key and correlation ID.
- Repeating the same semantic command with the same identity and payload returns the prior or current resource/result.
- Reusing a key with a different payload fails closed as an idempotency conflict.
- Exactly one active `DownloadJob` exists per device. An identical request returns that job; a different request queues or returns `DOWNLOAD_JOB_CONFLICT` and does not mutate the current job.
- Local pause, resume and cancel commands are version-checked and idempotent. Cancel is terminal; a later download requires a new `DownloadIntent`.

## Retry classes

| Class | Examples | Recovery |
|---|---|---|
| Transient transport | Network unavailable, URL/intent expiry, rate limit, OS background restriction | Bounded exponential backoff with jitter; honor `Retry-After`; refresh authorization references without discarding verified parts. |
| User/policy wait | Metered confirmation, Wi-Fi policy, storage selection, adult gate | No automatic retry while input is absent. Persist a truthful waiting state. |
| Identity mismatch | Range/object identity mismatch, manifest digest changed | Discard only the mismatched partial object; never concatenate different identities; restart against the exact current object. |
| Deterministic integrity | Schema, signature, checksum, traversal, bounds, compromised key | No byte retry as recovery. Quarantine target, retain old active version and require a new corrected signed pack/trust state. |
| Authorization/safety | Expiry, revocation, recall, stale revocation/trust state | Refresh authoritative state. A cached allow never wins. Do not delete ownership provenance. |
| Atomic commit interruption | Crash during activation or rollback | Read the durable commit marker/pointer and finish to one complete old or new verified state; never expose an intermediate generation. |
| Reconciliation | Outbox/acknowledgement failure | Bounded idempotent replay; on exhaustion keep freshness-required starts blocked and open operator/support recovery. |

## Resume identity

HTTP Range resume is valid only when all of the following remain equal:

- `DownloadJob` lineage and exact manifest digest;
- immutable object identity and version/ETag contract;
- normalized asset path and declared size;
- expected SHA-256 digest;
- verified byte ranges with non-overlapping bounds.

Any mismatch produces `DOWNLOAD_RESUME_IDENTITY_MISMATCH`. The runtime never treats transferred bytes, `DOWNLOADED`, or a `DownloadReceipt` as an integrity or activation receipt.

## Crash recovery

1. Persist staging generation, verification receipt and intended old/new pointer before the atomic commit.
2. Atomically commit the active pointer and activation record in one local transaction or an equivalent crash-consistent primitive.
3. On startup, read the pointer and commit record before exposing content.
4. If commit did not occur, keep the old active generation and quarantine or resume the target.
5. If commit occurred, expose only the complete new verified generation and retain the prior last-known-good version until protection rules allow cleanup.
6. If neither state can be proven complete, expose no partial pack and use the approved child-safe fallback/`SCREEN_HANDOFF`.

## Retry exhaustion and support

Retry counts, time budgets and latency targets are measurements/configuration, not invented product SLAs. Each retryable error has a bounded operational policy. Exhaustion results in a stable recoverable or blocking state with a parent action and, where the Error Catalogue requires it, an operator or support path. It never creates an infinite spinner or repeated cost-bearing metered transfer without adult confirmation.
