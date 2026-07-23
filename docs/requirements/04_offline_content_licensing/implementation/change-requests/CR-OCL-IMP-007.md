# CR-OCL-IMP-007 — Physical Data, RLS and Retention Ownership

- Status: `OPEN_REQUIRES_DATA_PRIVACY_SECURITY_DECISION`
- Priority: `P0_IMPLEMENTATION_BLOCKER_FOR_MIGRATION`
- Owners: Data Architecture; Privacy; Security; Legal; MOD-PACK; MOD-ENT
- Requirement change: `NONE_REQUESTED`

## Gap

`Data_Impact_Matrix.csv` is logical only. Physical tables, field-level classifications, retention ownership, append-only constraints, RLS policies and server/device projection boundaries are not approved. `OCL-OD-021` remains open for retention durations.

## Requested decision

Approve:

- physical aggregate/projection ownership;
- server versus device-local persistence;
- field allowlists and forbidden data;
- keys, uniqueness, monotonic and immutability constraints;
- transactional outbox/idempotency/audit design;
- RLS principal/resource policies;
- configurable retention classes without invented durations;
- migration/backfill/rollback or forward-fix strategy.

## Acceptance

No raw Offline License, signed URL, private key, child PII or unrestricted fingerprint is stored. Mobile/web performs no business-critical direct PostgREST write. RLS negative tests cover ChildProfile, cross-Household/device, Support, Agent and operator SoD denial.
