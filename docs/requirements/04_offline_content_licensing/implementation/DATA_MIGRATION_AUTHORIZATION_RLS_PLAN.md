# Offline Data, Migration, Authorization and RLS Plan

- Status: `PLANNING_BASELINE_APPROVED`
- Migration creation in this task: `NONE`
- RLS modification in this task: `NONE`
- Retention authority: `OCL-OD-021 OPEN_NON_BLOCKING`

## Server versus device authority

Server data may represent pack definitions/releases, signed manifest metadata, compatibility policy, Download Intent/reference authorization, Offline License lineage, recall/revocation, trust/key metadata, device-content projection, rollout, integrity incidents, idempotency, outbox and audit.

`DownloadJob`, `DownloadPart`, `DownloadReceipt`, `StorageReservation`, `CacheEvictionPlan`, `InstalledPack`, `InstalledPackVersion`, `PackActivationRecord`, `PackUpdatePlan`, `PackRollbackRecord`, `SessionContentLease` and trusted-time device evidence remain device-local unless a future contract explicitly defines a masked server projection. Server presence never proves local installation or activation.

## Migration order

1. Accept `CR-OCL-IMP-001/002/003/004/005/007`.
2. Add pack definition/release/manifest/asset descriptor/compatibility structures keyed to existing Published Release facts.
3. Add rollout policy and immutable publish/revoke references.
4. Add Offline License registry, lineage, refresh workflow and append-only revocation entries under `MOD-ENT`.
5. Add Download Intent and short-lived delivery-reference metadata; do not persist raw provider secrets in business rows.
6. Add device-content status and idempotent acknowledgement projections.
7. Add recall, trust-bundle, signing-key metadata and integrity-incident records; private signing keys are excluded.
8. Add idempotency, transactional outbox and append-only audit structures.
9. Apply uniqueness, foreign-key, state/version and monotonic guards.
10. Apply and test RLS before enabling read/write paths.
11. Backfill existing released references with synthetic/staging verification first.
12. Enable read paths, then commands, with dual-read/forward-fix controls where necessary.

## Constraint plan

- Published manifest/release version and digest are immutable.
- Offline License lineage and revocation version are monotonic.
- One semantic command result per actor/resource/idempotency fingerprint.
- Reusing an idempotency key with a different payload fails closed.
- Outbox row and domain mutation commit atomically.
- Approval/publish/recall/key transitions require independent actors where specified.
- Device acknowledgements cannot mutate ownership, entitlement, recall authority or approval state.
- No child nickname, birth data, history, payment data, raw token, signed URL, private key or unrestricted fingerprint is permitted.

## Authorization and RLS

| Principal | Allowed scope | Explicit denial |
|---|---|---|
| Authenticated adult/member | Exact Household/member/device/pack projection allowed by Core API policy | Other Household/device, raw license, key/incident data, operator mutations |
| `R-OWNER` / `R-COADMIN` | Approved Household device operations | Ownership assertion, distribution/key/recall authority |
| `R-CAREGIVER` | Granted child/pack scope and adult-mediated recovery | Broader Household/device or security detail |
| ChildProfile | None; not an auth principal | Every API and database operation |
| `R-RELEASE` | Exact release/pack workflow permission | Key custody and Safety recall outside permission |
| `R-SAFETY` | Exact-scope recall workflow | Pack build/publish or key lifecycle without permission |
| `R-SECURITY` | Key/trust/incident workflow under dual control | Product approval, ownership or entitlement mutation |
| Support | Masked, audited diagnostic reads only where approved | Clearing recall, key action, entitlement grant |
| Agent | No approval, publish, revoke, recall or key transition | All privileged mutations |

Mobile/web clients do not perform business-critical direct PostgREST writes. Core API enforces authorization; RLS remains defense-in-depth.

## Retention and privacy gate

Until `OCL-OD-021` is closed, migrations may define data classes and configurable expiry fields but must not hard-code production retention durations. Collection is minimized; telemetry is aggregate/pseudonymous; legal hold requires a separate authority and audit.

## Rollback and forward-fix

- Use expand–migrate–contract for compatible changes.
- Never roll back by weakening constraints, disabling RLS or changing a released manifest in place.
- A failed backfill leaves new reads disabled and old behavior intact.
- Security/audit migrations prefer forward-fix when destructive rollback would remove provenance.
- Every migration task must include reset, RLS, idempotency, outbox and restoration tests.
