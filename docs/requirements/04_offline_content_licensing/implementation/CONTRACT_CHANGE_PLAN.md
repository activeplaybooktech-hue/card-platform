# Offline Content & Licensing — Contract Change Plan

- Status: `PLANNING_BASELINE_APPROVED`
- Contract mutation in this task: `NONE`
- Released baseline: `platform-api-1.1`
- Future contract version: `[OWNER/CONTRACT DECISION REQUIRED]`

## Principles

1. Do not mutate `platform-api-1.1`, released JSON Schemas or `PackActivated` semantics in place.
2. Every change is additive and versioned, with compatibility analysis and generated TypeScript/Dart types.
3. `API-OCL-FAM-017` is a device-local pause/resume/cancel contract. It is not automatically an HTTP endpoint.
4. The candidate Ownership/Entitlement Offline License contract must be reconciled rather than duplicated.
5. A signature-valid pack never grants entitlement, and an Offline License never proves pack integrity.

## OpenAPI capability groups

| Group | Capability IDs | Required semantics |
|---|---|---|
| Family pack reads | `API-OCL-FAM-001/002/008/014/016` | Eligible projection, released detail, compatibility, storage guidance and truthful job status |
| Offline License | `API-OCL-FAM-003..005` | Idempotent issue/refresh, masked status, exact device/source/pack lineage |
| Delivery authorization | `API-OCL-FAM-006/007` | Download Intent and exact-object reference refresh |
| Device acknowledgements | `API-OCL-FAM-009..013/015/018..020` | Install/integrity/state/recall/removal/activation/reconciliation reports that never grant rights |
| Device-local control | `API-OCL-FAM-017` | Version-checked local pause/resume/cancel; cancel terminal |
| Operator pack lifecycle | `API-OCL-OPS-001..007/012` | Definition, build, validation, approval, distribution and comparison |
| Operator safety/security | `API-OCL-OPS-008..011/013/014` | Recall, inspection, key lifecycle, compromise and trust-bundle publication |

Exact paths, request shapes and the next version number are outputs of `CR-OCL-IMP-001`; this package does not invent them.

## JSON Schema plan

| Contract | Current gap | Future versioned output |
|---|---|---|
| Release Manifest | No approved signature/canonicalization envelope | Additive signature metadata implementing `OCL-OD-016` without reinterpreting released v1 |
| Offline Pack Manifest | Missing explicit canonical input, manifest/file-set digest, minimum-safe-version and recall bindings | Versioned per-asset schema with bounded fields, normalized paths and signature envelope |
| Offline License | Candidate is not released | Minimal signed claims, device/source/pack/audience binding, lineage and monotonic versions |
| Download Intent/reference | No canonical provider-neutral schema | Exact manifest/object identity, bounded expiry and refresh lineage |
| Trust Bundle | No released monotonic replacement contract | Signed immutable bundle with key metadata and rollback defense |
| Recall/revocation projection | No released exact-scope device projection | Signed scope, severity/action, version, effective time and acknowledgement reference |
| Device acknowledgement | No canonical install/activation/reconciliation receipts | Opaque references and allowlisted status; no local entitlement or raw paths |

Golden vectors must cover RFC 8785 canonicalization, excluded signature value, Ed25519 verification, SHA-256 file and file-set identity, unsupported required semantics, duplicate normalized path, compromised/unknown key and stale trust bundle. Test keys are synthetic only.

## Event plan

`Event_Matrix.csv` contains 43 candidate rows including the existing `PackActivated` collision marker. `State_Transitions.csv` emits 35 additional names absent from that matrix. `CR-OCL-IMP-003` must classify every name as:

- external versioned domain event;
- internal aggregate transition signal;
- device-local event;
- telemetry-only observation; or
- rejected alias.

`InstalledPackActivated` is the device activation candidate. Existing `PackActivated` remains the physical claim/entitlement event until a separately versioned contract says otherwise.

## Error plan

`CR-OCL-IMP-004` must resolve:

- `PACK_APPROVAL_CONFLICT`;
- `PACK_PUBLISH_BLOCKED`;
- `PACK_REMOVAL_FAILED`;
- `PACK_SIGNATURE_INVALID`;
- the relationship between `PACK_SIGNATURE_INVALID` and canonical `MANIFEST_SIGNATURE_INVALID`.

No implementation may pick aliases silently. Parent copy, child-safe projection, retry class, audit, privacy and support path must remain explicit.

## Compatibility gates

- Old clients safely reject unsupported required semantics.
- New clients preserve released v1 reads where compatibility is approved.
- No event consumer is forced to reinterpret an existing name.
- Generated TypeScript and Dart artefacts are reproducible and diff-reviewed.
- Contract tests prove all required POST idempotency and correlation headers.
- Contract release notes name migration, rollback/forward-fix and deprecation windows without inventing dates.
