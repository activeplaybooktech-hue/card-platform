# Offline Content & Licensing — Product Owner Decision Record

- Decision date: `2026-07-23`
- Authority: direct Product Owner directive in the Offline Content & Licensing task
- Decision status: `PROVISIONAL_PRODUCT_OWNER_SIGNED`
- Applies to: `OFFLINE-CONTENT-LICENSING-1.0`
- Production implementation authorization: `NOT_GRANTED_BY_THIS_DOCUMENT`
- Contract changes: require a separately authorized, versioned contract task
- Human visual approval: remains a separate gate after deterministic evidence is rendered

## 1. Decision boundary

The Product Owner authorizes the documented conservative P0 baseline below so the FRS can be reviewed as one coherent functional baseline. “Provisional” means the behavior is signed for the documentation and acceptance baseline but remains subject to the named Architecture, Security, Privacy, Release or Mobile release gate before production implementation.

No decision below:

- creates or changes `OwnershipRight`;
- makes Offline Content resolve entitlement;
- permits an Agent to approve, publish, revoke, recall or rotate a key;
- authorizes a storage/CDN/signing provider;
- creates a numeric SLA/SLO without measurement;
- permits runtime generative AI, autoplay or Child Play commerce.

## 2. Signed P0 decisions

| Decision | Selected P0 baseline | Status | Accountable release gate |
|---|---|---|---|
| `OCL-OD-001` | Inherit approved `OD-016` TTL classes without widening. | `CLOSED_INHERITED_APPROVED` | Entitlement; Security |
| `OCL-OD-002` | Inherit maximum five active offline-licensed devices per source; this is not the IAM trusted-device count. | `CLOSED_INHERITED_APPROVED` | Entitlement; Security |
| `OCL-OD-003` | Server-derived issued/expiry time plus rollback-resistant last securely observed time; monotonic elapsed time is same-boot evidence only. Conflicting or insufficient evidence blocks a new affected start and requests Parent refresh; it does not delete the pack or interrupt a session outside the approved recall matrix. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Security; Mobile |
| `OCL-OD-004` | Inherit `OD-016`: owned-owner 30 days, Household grant 14 days, subscription 7 days, temporary access at most 72 hours; exact source expiry and narrower safety policy still cap the license. | `CLOSED_INHERITED_APPROVED` | Entitlement; Security |
| `OCL-OD-005` | Consumer v1 has no client hard-coded pack-count or byte quota. Download is admitted by measured device space plus active/session/LKG protection. Adults explicitly manage installed packs; no silent content eviction. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Mobile; Product |
| `OCL-OD-006` | Automatic/background downloads default to Wi-Fi. An adult may start a metered download only through explicit confirmation. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Product; Mobile |
| `OCL-OD-007` | Metered-network confirmation is required for every new Download Intent in P0; resuming the same intent does not ask again unless the network policy version changes. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Product; Mobile |
| `OCL-OD-008` | Automatic update is off in consumer P0. Safety-required targets may be offered or downloaded only by signed/versioned policy; activation still waits for verification and the active-session safety boundary. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Product; Safety; Release |
| `OCL-OD-009` | Background transfer may continue only when the platform permits it. Restriction is an explicit waiting state, never a fake failure or success. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Mobile |
| `OCL-OD-010` | One active transport Download Job per device; additional eligible intents queue deterministically. Verification/install may proceed independently only when storage and active-pointer guards remain valid. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Mobile; Reliability |
| `OCL-OD-011` | Provider-neutral HTTP Range resume is permitted only when exact object identity, range and digest are verifiable. Otherwise restart the affected asset, not verified unrelated assets. No fixed chunk size is approved. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Mobile; Architecture |
| `OCL-OD-012` | No delta pack update in consumer P0; use full immutable target generations. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Product; Mobile; Security |
| `OCL-OD-013` | Retain one verified LKG generation per installed pack in addition to the active generation; staging may temporarily add one target. Never evict active, pinned or required LKG content. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Product; Mobile |
| `OCL-OD-014` | Exact-scope recall actions: `CRITICAL_IMMEDIATE` performs an immediate child-safe stop and handoff; `HIGH_SAFE_BOUNDARY` allows only progress to the next approved safe boundary and then blocks; `STANDARD_BLOCK_NEXT_START` preserves the current pinned session and blocks the next affected start. No action deletes ownership provenance or in-use bytes. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Safety; Child Safety; Security |
| `OCL-OD-015` | Root/jailbreak/integrity signals are observe-only in P0 and cannot independently deny ownership or access. Any future enforcement needs a versioned Security/Privacy decision. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Security; Privacy |
| `OCL-OD-016` | Offline Pack Manifest v1 uses Ed25519 over RFC 8785 canonical JSON with the signature value excluded from the signing input; `key_id`, schema version and SHA-256 manifest/file digests are explicit. Unsupported required semantics fail closed. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Architecture; Security |
| `OCL-OD-017` | Rotation is risk/event driven. Keys transition through proposed, independently approved, active, verify-only and retired/compromised states. A non-compromised old key remains verify-only while a supported installed pack depends on it; a compromised key bypasses overlap and triggers exact impact analysis, recall/revoke/supersede and device reconciliation. Root-trust replacement requires a separately versioned trust-distribution contract. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Security; Architecture; Release |
| `OCL-OD-018` | Reuse canonical `R-RELEASE`, `R-SAFETY` and `R-SECURITY`; do not introduce `PACK_OPERATOR` or `INDEPENDENT_PACK_APPROVER` in P0. Builder/author and independent approver must differ. Publish, revoke, recall and key activation/revocation require dual control and mandatory audit. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Product; Security; Release |
| `OCL-OD-019` | Consumer P0 distributes per-asset objects; no archive/container format is introduced. Path/bounds checks remain mandatory for every object and manifest entry. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Architecture; Security |
| `OCL-OD-020` | P0 rollout is limited to synthetic/internal devices. Any percentage, regional or production cohort requires a later signed rollout decision and measured stop criteria. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Product; Release |
| `OCL-OD-022` | Automatic cache eviction is off. Explicit adult cleanup may remove only safe re-downloadable cache or an unpinned, non-active, non-required-LKG generation. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Product; Mobile |
| `OCL-OD-023` | Release owns minimum app version; Safety owns a higher exact-scope minimum-safe-version override. Both are signed/versioned inputs. The stricter effective value wins for install, activation and rollback. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Release; Safety; Architecture |
| `OCL-OD-026` | School/organization offline licensing remains outside consumer v1. | `CLOSED_INHERITED_OUT_OF_SCOPE` | Product |
| `OCL-OD-027` | Use tiered capability profiles derived from runtime checks and measured device classes; no marketing model name or unmeasured numeric performance floor is authorized. Unknown capability blocks the new target but preserves a still-safe active version. | `PROVISIONAL_PRODUCT_OWNER_SIGNED` | Mobile; Product |

## 3. Non-P0 decisions

These decisions do not block approval of the functional P0 baseline and remain explicit release/pilot gates:

| Decision | Classification | Required handling |
|---|---|---|
| `OCL-OD-021` telemetry/incident/audit retention | `P1_PRIVACY_LEGAL_GATE` | Collect only minimal pseudonymous operational data; approve duration before production retention. |
| `OCL-OD-024` video quality/codec policy | `P1_MEDIA_MEASUREMENT_GATE` | Use only existing released deterministic variants; select future profiles after device/media measurement. |
| `OCL-OD-025` CDN/object-storage provider | `P1_PROCUREMENT_ARCHITECTURE_GATE` | Keep delivery contracts provider-neutral; no provider is selected here. |

## 4. P0 screen authority

`ODG-009` is already approved: `F-*`/`O-*` are canonical and `FA-*`/`OP-*` are legacy aliases. The canonical P0 Offline screen is:

```text
FA-PACK-001 (legacy alias)
  -> F-026 (canonical P0 screen)
```

The `OCL-P-*` inventory rows are state/journey candidates under `F-026`, not new canonical Screen IDs. Operator and Child Play candidates remain future screens unless a canonical catalogue mapping and priority are approved. Child-safety behavior itself remains a P0 acceptance requirement even when no separate Child screen is introduced.

## 5. Approval semantics

This record is evidence that the Product Owner authorized the provisional P0 behavior in the task. It is not:

- a Security/Architecture production sign-off;
- a human visual approval;
- permission for Codex/Agent to approve or publish a release;
- approval to modify OpenAPI, database, RLS, application code or provider configuration.
