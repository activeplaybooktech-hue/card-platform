# CR-OCL-IMP-002 — Schema, Signature, Trust and Recall Contracts

- Status: `OPEN_REQUIRES_ARCHITECTURE_SECURITY_DECISION`
- Priority: `P0_IMPLEMENTATION_BLOCKER`
- Owners: Architecture; Security; Release; Entitlement; Privacy
- Requirement change: `NONE_REQUESTED`

## Gap

The released Release Manifest and content-pack manifest do not express the full signed P0 semantics. Offline License, Download Intent/reference, Trust Bundle, exact-scope recall projection and device acknowledgement contracts are not released.

## Requested decision

Approve additive versioned schemas implementing:

- Ed25519 over RFC 8785 canonical JSON;
- excluded signature-value signing input;
- explicit schema, key, manifest and file-set identity;
- SHA-256 per required asset;
- release, pack, generation, compatibility and minimum-safe-version bindings;
- minimal Offline License claims and monotonic authorization/revocation lineage;
- signed monotonic Trust Bundle and recall/revocation projection;
- provider-neutral download object references and masked device receipts.

## Explicit exclusions

No production KMS/HSM, root-trust distribution mechanism, provider, key reuse or private-key storage is approved by this CR. Those need Security/Architecture decisions and `CR-OCL-IMP-008`.

## Acceptance

Compatibility analysis and deterministic positive/negative vectors pass. Unsupported required semantics fail closed. No child PII, raw token, signed URL, private key or unrestricted fingerprint is present.
