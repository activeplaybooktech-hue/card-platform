# Offline Scan and Linker Model — Phase 4

- Status: `DRAFT_FOR_OWNER_REVIEW`
- Phase: `PHASE_4_OFFLINE_AND_COMPATIBILITY`
- Canonical Use Cases: `UC-SCAN-001; UC-LINK-001`
- Primary owners: `MOD-SCAN; MOD-LINKER`
- Authoritative dependencies: `MOD-PACK; MOD-RELEASE; MOD-PHYSICAL; MOD-SAFETY; MOD-ENT; MOD-SESSION`
- Offline baseline: `OFFLINE-CONTENT-LICENSING-1.0`
- Production implementation: `NOT AUTHORIZED`
- Last updated: `2026-07-24`

## 1. Purpose

Đặc tả cách Scan và Linker dùng local data khi không có mạng mà vẫn giữ nguyên release, integrity, recall, entitlement và child-safety boundaries. Tài liệu không định nghĩa pack schema production, không cài storage/scanner package và không sửa OpenAPI, JSON Schema, migration hoặc RLS.

## 2. Authoritative inherited baseline

Phase 4 inherits the Product Owner signed Offline Content baseline:

- only one `ACTIVE` verified immutable pack generation is visible to runtime;
- pack manifest verification uses the approved P0 signing profile and required file digests;
- the pack carries an exact released Linker projection reference and digest;
- runtime cannot read staging, partial, failed, quarantined, recalled or revoked data;
- recall/revocation version observed by the device wins over cached allow in exact affected scope;
- reconnect reconciliation happens before a new affected start;
- active Session behavior follows `OCL-OD-014`;
- offline runtime has no generative AI/provider route, autoplay, child paywall or technical error dump;
- presence of bytes, Public Card ID or Offline License does not create ownership.

`OD-021` remains open for the public metadata cache trust profile. Phase 4 may require a mapping object to be protected by the already verified pack manifest/digest, but cannot declare that this automatically closes OD-021 or defines the final mapping contract.

## 3. Boundary

```text
Published Release
        ↓
Signed OfflinePackManifest + verified required objects
        ↓
InstalledPackVersion VERIFIED
        ↓
Atomic InstalledPack ACTIVE generation
        ↓
OfflineScanLinkerContext pins exact generation/version tuple
        ↓
Local Public Card Mapping + Edition/Recall/Compatibility
        ↓
Submitted CardSelectionSet
        ↓
Local released RelationProjection + LinkerRuleSet
        ↓
Deterministic ResolutionResult or approved safe fallback
        ↓
Play Session
```

Offline Pack is a delivery/installed-state boundary. It is not the system of record for Card Master, relation truth, safety, ownership or entitlement.

## 4. OfflineScanLinkerContext

One offline scan/resolve attempt uses one immutable context:

| Field family | Minimum logical content | Invariant |
|---|---|---|
| Pack identity | Pack ID/version; installed slot; active generation; pointer version | Exactly one `ACTIVE` verified generation |
| Integrity | Manifest digest; file-set digest; verification receipt/verifier version | Every required object verified before activation |
| Release | Release ID/version/status; minimum app/safe versions | Exact published release; no suspended/recalled target |
| Mapping | Public-card mapping projection ID/version/digest/schema | Same active generation and release |
| Physical status | Edition/status/compatibility projection version | Same active generation or newer trusted exact-scope recall overlay |
| Linker | RelationProjection and LinkerRuleSet IDs/versions/digests | Exact released compatible binding |
| Safety/routing | Safety policy; age/mode/language profile versions | Exact compatible released profiles |
| Fallback | Approved fallback catalogue/content manifest versions | Same active generation/release |
| Authorization | Offline License/effective decision reference/version | Independent allow; does not grant rights |
| Recall | Highest trusted observed recall/revocation/minimum-safe versions | Wins cached allow in exact scope |
| Session | Session Content Lease/pinned generation when play starts | Ordinary update/cleanup cannot change active view mid-session |
| Audit | Correlation; evaluation timestamp/evidence; safe version refs | No raw child data, frame or secret |

If any required member is absent, ambiguous or incompatible, the context is not `READY`.

## 5. Local Public Card Mapping

For a card to be resolvable offline, the active verified generation must contain or reference a verified local mapping projection whose minimum logical record includes:

- normalized public identifier/profile version or a privacy-minimized deterministic lookup key;
- opaque PhysicalCardID;
- Card Master/version reference;
- Physical Edition reference;
- mapping schema/version and source release;
- object digest and manifest file identity;
- compatibility/status projection references;
- no activation secret, ownership, claimant or Household data.

Requirements:

1. Mapping object is trusted only after pack manifest, object identity and digest verification.
2. Decoder candidate remains ephemeral until the local mapping and edition/status checks pass.
3. Missing/unknown/ambiguous mapping produces no guessed card identity.
4. Manual selection may show only released items present in the same verified context and must pass the same edition/recall checks.
5. Public Card ID remains public identification only and never proves ownership or access.
6. Local mapping lookup does not call a provider or upload a frame.
7. Exact mapping inclusion/coverage and final cache trust contract remain subject to `OD-021` and `ODG-OFF-001`.

## 6. Local Physical Edition and recall projection

The local context must support:

- edition lifecycle/status applicable to the pack release;
- release compatibility for the physical/digital pair;
- exact-scope recall/suspension/minimum-safe-version references;
- mapping/status projection versions;
- a safe action category without restricted incident detail.

The active pack snapshot is not proof that no newer recall exists globally. Offline runtime may use only the highest trusted recall state already observed on the device and must not claim global freshness while disconnected.

On reconnect, newer trusted recall/revocation/minimum-safe versions are applied before a new affected start. Numeric freshness/maximum-disconnected duration is not invented and remains `ODG-OFF-002`.

## 7. Local Linker rule bundle

The verified active generation must bind exact:

- RelationProjection ID/version/digest;
- LinkerRuleSet ID/version/digest;
- normalization and grammar profile versions;
- safety policy/profile version;
- age/mode/language routing profile versions;
- content availability manifest and fallback catalogue versions;
- source release ID/version.

The `content-pack-manifest.schema.json` currently lists generic files/digests but has no explicit fields for these semantic version bindings, minimum-safe-version or recall claims. This is an accepted versioned contract gap; no schema is changed here.

## 8. Compatibility decision

An offline resolution context is usable only when:

```text
pack generation is ACTIVE and verified
+ app/device/format compatibility allows use
+ mapping and physical status bind the same release context
+ relation projection and rule bundle bind the same release context
+ required safety/routing/fallback objects exist and verify
+ highest observed recall/revocation state allows exact capability
+ independent Offline License/effective access allows exact capability
= OFFLINE_CONTEXT_READY
```

Otherwise the result is one of:

- `OFFLINE_CONTEXT_VERSION_MISMATCH`;
- `OFFLINE_MAPPING_NOT_AVAILABLE`;
- `OFFLINE_MAPPING_INTEGRITY_FAILED`;
- `LINKER_OFFLINE_DATA_MISSING`;
- `LINKER_RELEASE_MISMATCH`;
- `OFFLINE_PACK_RECALLED`;
- independent authorization denial;
- safe fallback/stop outcome.

Compatibility is not entitlement. A compatible pack with no effective access cannot start protected content; a valid Offline License cannot make an incompatible/recalled pack usable.

## 9. No mix-and-match

A single recognition/resolution must not:

- read mapping from one generation and Linker rules from another;
- read a relation from active generation and episode/fallback from staging or LKG;
- combine bytes from two pack releases without an explicit released cross-pack compatibility contract;
- use a retained LKG directly without Offline Content atomically activating it as a safe target;
- use cached mapping/rules whose digests are not covered by the active manifest/verification receipt;
- accept a client-supplied release/rule version as authority.

Cross-pack combinations remain blocked by `ODG-OFF-003`. Absence of an approved contract yields missing/incompatible data rather than an inferred relation.

## 10. Recall precedence

For a new offline affected start:

```text
highest trusted observed safety recall / minimum-safe-version
        >
revocation / authorization version
        >
Offline License allow
        >
cached Effective Entitlement allow
        >
ACTIVE pack pointer
        >
bytes present
```

Requirements:

- recall applies only to its exact scope; unrelated valid cards/resources remain independently evaluable;
- recalled edition/pack/relation/content cannot be restored by client override or stale mapping;
- recall does not delete OwnershipRight provenance or decide compensation;
- Support or AI Agent cannot clear recall;
- active-session behavior is delegated to Offline Content/Play Session severity handling:
  - `CRITICAL_IMMEDIATE`: immediate child-safe stop/handoff;
  - `HIGH_SAFE_BOUNDARY`: progress only to next approved safe boundary, then block;
  - `STANDARD_BLOCK_NEXT_START`: preserve pinned current Session and block next affected start;
- Linker records/returns a requester-safe blocked outcome but does not own `SCREEN_HANDOFF`.

## 11. Missing-data classification

| Missing/incompatible item | Semantic treatment | User-safe path |
|---|---|---|
| Public-card mapping | No PhysicalCardID is established | Local manual library, another card or stop |
| Edition/status/recall projection | Card is not usable | Explain it cannot be checked safely; choose another card/stop |
| Relation projection or rule set | No explicit local relation can be trusted | `UNRESOLVED` only when absence is a valid released lookup outcome; otherwise technical missing-data block |
| Safety rules | Fail closed; no semantic/playable result | Choose another card/stop |
| Age/mode/language route | Preserve truth candidate; route unavailable | Approved fallback/change settings/cards when allowed |
| Episode/content asset | Preserve semantic result; separate content unavailable | Approved static/caregiver fallback or stop |
| Approved fallback itself | No synthetic fallback | Natural safe stop; Play Session owns any handoff |
| Offline License/access evidence | Preserve semantic truth but block protected start | Adult-safe recovery outside Child Play |
| Recall/trust evidence conflicts | Fail closed for new affected start | Reconnect/adult recovery |

`UNRESOLVED` must mean no explicit compatible released relation, not “local file missing” or “license denied”. Missing technical data remains an orthogonal availability/integrity outcome.

## 12. Fallback order

The runtime may choose only an explicitly released, integrity-verified fallback compatible with the same active generation/context:

1. Compatible released local episode for the exact ResolutionResult.
2. Approved local static sequence or caregiver fallback explicitly bound to the outcome/profile.
3. Change cards or choose a locally supported card.
4. Natural safe stop.

The exact product choice among valid fallback forms when a semantic relation has no episode remains under `ODG-LINK-005`. Runtime must never:

- generate fallback text/media;
- jump to an unrelated episode;
- autoplay;
- pull content from staging/unverified/LKG bytes;
- show price/paywall to a child;
- display checksum/license/recall internals on Child Play.

## 13. Determinism and provenance

The Phase 3 determinism key is extended offline with:

```text
pack_id + pack_version
+ active_generation_id + pointer_version
+ manifest_digest + file_set_digest + verification_receipt_version
+ local mapping/status projection versions
+ relation/rule/safety/routing/fallback versions
+ highest observed recall/revocation/minimum-safe versions
+ Offline License/effective decision versions
+ Session Content Lease version when applicable
```

Same complete tuple produces the same mapping, compatibility decision, semantic result and fallback reference. Missing members fail closed; clock, database order and network reachability do not create a different truth result.

`CardCombinationResolved` must reference the offline pack/generation/manifest/verification and local projection/rule versions when an offline resolution commits.

## 14. Reconnect reconciliation

Before a new affected start after reconnect:

1. Fetch/verify trusted key, recall/revocation and minimum-safe projections through the Offline Content contract.
2. Apply monotonic newer exact-scope restrictions.
3. Refresh effective access/offline-license state when required.
4. Re-evaluate active generation compatibility.
5. Activate a replacement only through Offline Content atomic activation.
6. Rebuild a fresh OfflineScanLinkerContext.
7. Deduplicate allowed queued telemetry/audit acknowledgements.

Reconnect must not silently swap an active Session’s pinned generation except as required by the approved recall severity action.

## 15. Privacy, security and audit

- Mapping/pack objects contain common released data, not family/child history.
- No camera frame, thumbnail, raw child data, activation secret, Offline License token or signing private key enters logs.
- Full public identifier should not be retained in audit; use safe opaque mapping/card references and versions.
- Audit records local context validation, missing/integrity/mismatch/recall category, exact safe version refs and correlation.
- Retention remains bounded and subject to OCL-OD-021/ODG-LINK-004.
- Client cannot override active generation, recall, safety, access or release versions.

## 16. UI boundary

- `F-028`: offline scan uses verified local mapping only; missing mapping offers local manual selection.
- `F-029`: manual catalogue contains only verified released local items from the active context.
- `F-030`: result clearly distinguishes usable local result, missing local data, recall/safety block and no-content fallback.
- Child-facing copy uses everyday language and no technical detail/paywall/wrong-answer state.
- `F-026` remains Offline Content pack-management Trust Layer and is not duplicated here.
- `SCREEN_HANDOFF` remains Play Session.

## 17. Source conflicts and contract gaps

1. `content-pack-manifest.schema.json` has generic file digests but no explicit mapping/projection/rule/safety/routing/fallback binding fields.
2. It lacks explicit manifest digest, canonical signing-input declaration, minimum-safe-version and recall claims identified by `OCL-GAP-002`.
3. `release-manifest.schema.json` item types do not explicitly include RelationProjection, LinkerRuleSet or PublicCardMapping.
4. OpenAPI has no offline local-context contract and no released trust/recall reconciliation endpoint.
5. `CardCombinationResolved` lacks offline pack/generation/verification provenance.
6. `OD-021` remains open for public metadata cache trust semantics.
7. Exact cross-pack combination behavior and recall freshness duration are not approved.

## 18. Owner Decisions and inherited decisions

Inherited Product Owner signed:

- `OCL-OD-014`: recall severity action.
- `OCL-OD-016`: Ed25519/RFC 8785/SHA-256 manifest profile.
- `OCL-OD-017`: key lifecycle/compromise.
- `OCL-OD-023`: release minimum app version and stricter safety minimum.
- `OCL-OD-027`: tiered capability compatibility.

Still open/blocking:

- `OD-021`: public metadata cache signature/trust profile.
- `ODG-LINK-004`: resolution/audit retention.
- `ODG-LINK-005`: exact valid-relation/no-episode behavior.
- `ODG-OFF-001`: offline public-card mapping coverage and final contract.
- `ODG-OFF-002`: numeric recall freshness/disconnected policy.
- `ODG-OFF-003`: cross-pack/multi-release combinations.

Phase 4 treatment of `ODG-LINK-006`: exact active-generation binding and exact released projection/rule digests are inherited from the signed Offline baseline. Compatible version ranges are not approved. A downstream versioned contract gap remains; no owner status is silently changed.

## 19. Acceptance anchors

- `offline_public_card_mapping.feature`
- `linker_offline.feature`
- `offline_release_compatibility.feature`
- `offline_recall.feature`
- `offline_missing_data.feature`

## 20. Non-goals

No storage/download/install implementation, pack/schema/OpenAPI/event modification, cryptographic code, migration/RLS, package installation, provider call, AI generation, production mapping/rule publication or visual approval.
