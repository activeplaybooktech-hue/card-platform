# CR-OCL-IMP-004 — Error Catalogue Canonicalization

- Status: `OPEN_REQUIRES_BA_CONTRACT_OWNER_DECISION`
- Priority: `P0_IMPLEMENTATION_BLOCKER`
- Owners: BA Owner; API Contract Owner; Mobile; Operator; Security
- Requirement change: `POSSIBLE_TRACE_CORRECTION_ONLY_AFTER_APPROVAL`

## Gap

P0 traceability references four errors absent from `Error_Catalogue.csv`:

- `PACK_APPROVAL_CONFLICT`;
- `PACK_PUBLISH_BLOCKED`;
- `PACK_REMOVAL_FAILED`;
- `PACK_SIGNATURE_INVALID`.

The catalogue already contains `MANIFEST_SIGNATURE_INVALID`, creating an unresolved naming/semantic question for `PACK_SIGNATURE_INVALID`.

## Requested decision

For each missing name, approve a new canonical error or map it to an existing canonical error. Define status, retryability, parent copy, child-safe projection, operator recovery, audit, privacy and support handling. Do not silently alias during implementation.

## Acceptance

Every error referenced by P0 traceability resolves exactly once. Child Runtime receives only safe projections. Retry classification agrees with `Retry_and_Recovery_Policy.md`. Deterministic integrity failures never trigger blind byte retry.
