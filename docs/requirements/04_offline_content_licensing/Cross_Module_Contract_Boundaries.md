# Offline Content & Licensing — Cross-Module Contract Boundaries

## Status

- Baseline: `OFFLINE-CONTENT-LICENSING-1.0`
- Status: `PROVISIONAL_PRODUCT_OWNER_SIGNED`
- Authority: `OCL-OD-018`, `OCL-OD-019`, `OCL-OD-023`, `OCL-OD-026`, `OCL-OD-027`

## Non-equivalent concepts

| Concept | Authoritative owner | Purpose | Must not be treated as |
|---|---|---|---|
| `ReleaseManifest` | Release | Maps an approved published release to immutable production artifacts and provenance. | An installable device pack, download receipt, license, or entitlement decision. |
| `OfflinePackManifest` | Offline Content & Licensing build output, sourced only from released facts | Signed device-verifiable inventory of one offline pack version, including schema version, pack/version identity, compatibility facts, immutable release/linker/media references, asset sizes and SHA-256 digests. | A release approval, download state, installed state, or access grant. |
| `DownloadJob` | Offline transport coordinator | Retryable/idempotent transport state for exact manifest and object identities. `DOWNLOADED` means bytes arrived only. | A verified install or active pack. |
| `InstalledPackVersion` | Device pack registry | One staged or verified local pack version and its immutable verification result. | The active slot by itself. |
| `InstalledPack` | Device pack registry | Atomic slot/pointer selecting exactly one verified `InstalledPackVersion` as active. | A release, download job, license, or entitlement. |
| `OfflineLicense` | Entitlement service | Signed, device/pack/version/source/expiry/revocation-bound derivative credential issued only from an allow decision. | `OwnershipRight` or `EffectiveEntitlementDecision`. |
| `EffectiveEntitlementDecision` | Ownership & Entitlement | Authoritative source merge producing allow/deny and provenance for the current evaluation. | A cached offline license or installed-content fact. |

The module never creates `OwnershipRight` and never computes or overrides `EffectiveEntitlementDecision`. It may request, cache, verify, replace, expire, or apply revocation to an `OfflineLicense`.

## Release boundary

- Release owns publish approval, immutable release identity, release provenance, minimum app compatibility and release recall/revoke inputs.
- Offline Content & Licensing may build only from a published immutable release and must preserve the release identifier and manifest digest.
- `OfflinePackManifest` is a derived signed distribution contract. Its signature does not approve the source release.
- A new target is staged beside the current active version. The active pointer changes only after complete schema, signature, path, size, digest, compatibility, license, recall and revocation checks succeed.
- A failed target never mutates the active pointer. Recovery after interruption reads the durable activation record and resolves to either the old or new complete verified version; a mixed active view is invalid.

## Media boundary

- Media owns the canonical immutable `MediaAssetVersion`, checksum, size, MIME/codec metadata, provenance and release mapping.
- Offline packaging may select only assets referenced by the exact published release. It copies the authoritative digest and size into the `OfflinePackManifest`; it cannot rewrite or silently transcode a released master.
- The baseline transports per-asset objects. Provider URLs are short-lived delivery references and are neither manifest identity nor audit evidence.
- Media replacements require a new media version, new release mapping and new offline pack version.

## Linker boundary

- Linker owns the released deterministic binding from card/object identifiers to released content behavior.
- The pack carries an immutable released Linker projection reference and digest; it does not recompute unpublished links on the device.
- Missing or mismatched Linker bindings fail verification or route to an approved static fallback. The runtime never calls an AI/provider to synthesize a link or substitute content.

## Play and Child Runtime boundary

- Play receives only an atomic active-pack snapshot plus a valid runtime decision. It never reads staging, partial, downloading, failed, quarantined, recalled, or revoked versions.
- A `SessionContentLease` pins the exact active version for an active session. Ordinary update, cleanup, expiry or non-critical revocation does not delete in-use bytes.
- Recall precedence is `CRITICAL` immediate safe stop, `HIGH` stop at the next approved safe boundary, and `STANDARD` block the next affected start.
- Unavailable content routes to approved local fallback, `SCREEN_HANDOFF`, or an adult gate. Child Play shows no paywall, price, ownership detail, security terminology, raw error code, blame, autoplay, infinite feed, score, ranking or generative AI.

## Entitlement and recall precedence

For a new affected start, the decision order is:

1. Match exact device, pack, pack version, audience and schema.
2. Reject malformed or invalidly signed license/manifest.
3. Apply the highest observed signed recall/revocation state.
4. Evaluate trusted-time expiry without trusting wall-clock alone.
5. Confirm active-version integrity and compatibility.
6. Permit the start only when every result allows.

A cached allow never overrides a newer recall, revocation or compromise state. If trusted-time or revocation evidence conflicts, the module blocks the new affected start and requests an adult-mediated refresh; it does not delete ownership provenance or invent a new entitlement.

## Contract-change boundary

All API, event and JSON Schema entries marked as gaps are accepted versioned downstream contract tasks. This FRS defines required semantics but does not edit OpenAPI, schemas, database, RLS, storage/CDN providers or runtime code.
