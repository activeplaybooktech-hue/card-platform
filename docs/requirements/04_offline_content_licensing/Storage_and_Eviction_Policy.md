# Storage & Eviction Policy

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED`

## Principles

- Storage policy never changes ownership or entitlement.
- Estimation and reservation occur before download, then are revalidated.
- Eviction is deterministic from approved inputs and produces an explainable plan.
- No automatic deletion of active, session-pinned or required LKG generation.
- No write/delete outside the module sandbox.
- Parent consent is required where policy does not explicitly authorize safe cache cleanup.
- Automatic cache eviction is off in P0.
- Retain one required verified LKG generation for each installed pack in addition to the active generation.

## Logical storage classes

| Class | Examples | Default protection |
|---|---|---|
| Active | Current InstalledPackVersion | Never implicit eviction |
| Session pinned | Version/assets used by active session | Retain to safe boundary |
| Required LKG | Verified rollback target | Retain per approved policy |
| Staged | Partial/new target | Cleanup allowed after terminal failure, not during resumable job |
| Quarantined | Integrity failure evidence and corrupt bytes | Metadata retained; bytes removed per incident policy |
| Re-downloadable cache | Derivatives/temp data | Candidate for deterministic eviction |
| Telemetry queue | Minimal pending events | Bounded retention; no child PII |

## Eviction plan inputs

- Current free/required bytes.
- Active/session/LKG pins.
- Pack size and last-use bucket.
- Restore/re-download availability.
- Network policy.
- Recall/revoke status.
- Owner-approved priority policy.

Usage frequency may be used only as a coarse operational bucket, never as a child score or behavioral profile.

## Manual removal

- Show pack and estimated bytes.
- Explain that local content is removed but rights remain, when true.
- Require confirmation.
- Reject removal with `PACK_IN_USE` if a session pin exists.
- Do not silently replace a denied removal with broader deletion.
- Record local removal outcome and optional aggregate telemetry without child data.

## OS deletion/corruption

Health check detects missing/corrupt local generation, marks it unusable and chooses valid LKG or safe fallback. It does not recreate authorization from stale files.

## P1/release decisions

- Numeric installed-pack/storage quota after device measurement.
- Quarantine evidence retention.
- Backup eligibility/encryption.
- Restore behavior on metered network.
