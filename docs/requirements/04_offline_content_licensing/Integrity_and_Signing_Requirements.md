# Integrity & Signing Requirements

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; SECURITY_ARCHITECTURE_RELEASE_GATE_REQUIRED`

## Required controls

1. Only an exact Published Release is eligible for pack build.
2. OfflinePackRelease and manifest version are immutable after distribution approval.
3. Manifest has a verifiable signature and key/version reference.
4. Every required asset has normalized path, expected size and cryptographic digest.
5. Verification uses a deterministic signing input.
6. Manifest verification precedes trusting asset descriptors.
7. Every required asset passes verification before activation.
8. Verification receipt binds exact manifest digest, file-set digest, release, pack/version, verifier version and outcome.
9. Invalid target is quarantined and never exposed to Child Runtime.
10. Released pack is never updated in place.

## Manifest safety

- Bounded document/file/field sizes.
- Reject unknown required semantic version.
- Reject duplicate keys where parsing could be ambiguous.
- Normalize path before comparison.
- Reject absolute path, traversal, alternate separator escape, reserved path and duplicate normalized path.
- Write only inside validated staging root.
- No executable/plugin behavior unless explicitly allowlisted by a separately approved contract.

## Key lifecycle

- Private signing key never enters mobile client, source, database row, test fixture or log.
- Client trusts versioned public-key metadata anchored through an approved mechanism.
- Rotation supports a bounded overlap so valid old installed packs remain verifiable under policy.
- New key activation and old key retirement are separate auditable transitions.
- Key compromise triggers incident, key/manifest/release impact analysis, revoke/supersede workflow and device reconciliation.
- Agent cannot approve rotation, revoke or publish.

### P0 signing profile

- Signature algorithm: Ed25519.
- Signing representation: RFC 8785 canonical JSON.
- The signature value is excluded from the signing input; the envelope includes `schema_version`, `key_id`, algorithm and signature value.
- Manifest and file-set identity use SHA-256 digests.
- Unsupported required schema/semantic versions fail closed.
- Golden canonicalization/signature vectors are mandatory in the future versioned contract task.

### P0 key and compromise workflow

```text
PROPOSED -> APPROVED -> ACTIVE -> VERIFY_ONLY -> RETIRED
     |          |          |            |
     +----------+----------+------------+-> COMPROMISED
```

- proposer and approver are different authorized humans;
- activation, retirement and compromise require dual control and mandatory audit;
- a non-compromised old key remains `VERIFY_ONLY` while a supported installed pack depends on it;
- a compromised key bypasses normal overlap and triggers an Integrity Incident;
- incident workflow performs exact key/manifest/release/pack impact analysis, containment, supersede/recall/revoke and device reconciliation;
- root-trust replacement is a separately versioned contract and is not inferred from ordinary key rotation.

## Decisions not made here

- Key custody/KMS/HSM.
- Root trust update mechanism.
- Compression/archive format.

## Research rationale

TUF/Uptane motivate versioned signed metadata, full target verification, rollback/freeze defense and recoverable failure. For baseline `OFFLINE-CONTENT-LICENSING-1.0`, `OCL-OD-016` selects RFC 8785 as the canonical JSON representation and Ed25519 as the manifest-signature algorithm. Implementation-library selection remains outside this FRS.
