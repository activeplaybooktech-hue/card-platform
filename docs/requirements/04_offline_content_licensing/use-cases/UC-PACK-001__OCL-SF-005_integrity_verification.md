# UC-PACK-001 / OCL-SF-005 — Manifest & Asset Integrity Verification

## 1. Metadata

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; SECURITY_ARCHITECTURE_REVIEW_PASSED`

## 2. Capability, Feature and Use Case ID

`CAP-08;CAP-15`; `PACK-001`; `UC-PACK-001/OCL-SF-005`.

## 3. Module owner

`MOD-PACK` defines verification requirements; device verifier executes; Security owns trust policy.

## 4. Actors

Pack build/validation service, independent reviewer, device verifier, Security incident workflow.

## 5. Goal

Prove exact manifest and every required asset are authentic, complete, compatible and safe to materialize/activate.

## 6. Trigger

Pack build validation, completed download, retry, health check or integrity incident.

## 7. Preconditions

Bounded manifest bytes, trusted-key metadata, exact pack/release target and isolated staging.

## 8. Success postconditions

Immutable PASSED verification receipt binds exact manifest/file set/verifier/key/schema versions; no automatic activation.

## 9. Minimum guarantee on failure

Target is failed/quarantined, never visible to Child Runtime; active/LKG remains.

## 10. Scope and out of scope

In: schema/signature/release/compatibility/count/path/size/checksum and retry. Out: choosing signing algorithm/KMS/archive format.

## 11. Main flow

1. Enforce resource bounds.
2. Parse/validate schema/version.
3. Verify deterministic signing input/signature.
4. Verify release/pack/compatibility identity.
5. Normalize and validate all paths.
6. Compare required set/count.
7. Verify every size/checksum.
8. Persist receipt and result.

## 12. Alternative flows

Retry identical bytes with new attempt; re-download only corrupt/missing part; server-side pre-distribution validation.

## 13. Exception flows

Manifest missing/modified/unsupported, invalid signature/key, asset missing/extra/size/digest mismatch, traversal, decompression/resource exhaustion.

## 14. Business Rules

`BR-OFFPACK-002..004`, `BR-INTEGRITY-001..006`, `BR-OFFOPS-003..004`.

## 15. Field validation

Bound all counts/sizes/strings/nesting; reject duplicate/ambiguous normalized paths, unknown required versions and non-allowlisted media/behavior.

## 16. Authorization and recent auth

Device verification needs no user role but cannot alter trust policy. Operator validation/approval uses scoped RBAC/SoD.

## 17. Device requirements

Cryptographic verifier, streaming digest, bounded extraction/parser, durable receipt, sandbox staging and trusted-key update support.

## 18. Privacy

Pack contains released common content, no family/child/session history. Incident report omits raw token/device fingerprint.

## 19. Audit

Build/sign/validate/verify attempts, exact input/output digests, key/verifier/schema versions, result and correlation; no private key/raw malicious path logging.

## 20. UI screens and states

Parent `OCL-P-014`; Operator `OCL-O-004..006`, `OCL-O-009`, `OCL-O-015..017`. Child sees fallback only.

## 21. Data read/write

Read manifest/assets/trusted keys/compatibility. Write IntegrityVerification/receipt, quarantine state and IntegrityIncident reference.

## 22. Transaction boundary

Server build validation result and audit/outbox consistent. Local receipt is durable before status becomes PASSED.

## 23. Local atomicity

Target immutable during verification; receipt committed atomically; no per-file success exposes target.

## 24. Idempotency

Same attempt intent/input returns existing terminal receipt or new linked retry, never conflicting PASS results for mutable bytes.

## 25. Concurrency

Manifest/release/key supersession does not mutate pinned attempt; activation revalidates current safety/trust guards.

## 26. API mapping

`API-OCL-OPS-004`, `API-OCL-FAM-010`; gaps.

## 27. Event mapping

`OfflinePackValidationFailed`, `PackIntegrityVerified/Failed`, `IntegrityIncidentChanged`.

## 28. Error and recovery

Manifest/asset/verification errors; quarantine, safe redownload/retry, release halt and incident workflow.

## 29. Telemetry

Verification duration, bytes, failure category, verifier/schema/key version and device class; no content/raw path/token.

## 30. NFR

100% mandatory file verification before activation is inherited; measure time/memory/battery across pack/device classes.

## 31. Gherkin

`integrity.feature` and traversal/signature/tamper cases in `security_negative.feature`.

## 32. Negative security

Rollback/freeze/mix-and-match, malicious manifest, duplicate key/path, traversal, oversized input, key compromise and verifier bypass.

## 33. Dependencies

Published Release, manifest/signing trust, Media checksums/provenance, compatibility and incident response.

## 34. Owner Decisions

`OCL-OD-016`, `OCL-OD-017`, `OCL-OD-019`, `OCL-OD-023`.

## 35. Traceability

`OCL-TR-005`; item coverage `OCL-REQ-085..OCL-REQ-099`.

## 36. Definition of Ready

Manifest version/signing/path/resource-bound profiles and trusted-key lifecycle approved.

## 37. Definition of Done

All corrupt/unsigned/partial/malicious inputs fail closed without affecting active content; receipts are deterministic and auditable.
