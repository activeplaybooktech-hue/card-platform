# UC-PACK-001 / OCL-SF-011 — Operator Pack Build & Distribution

## 1. Metadata

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; RELEASE_SECURITY_UX_REVIEW_PASSED`

## 2. Capability, Feature and Use Case ID

`CAP-08;CAP-15`; `PACK-001;OPS-004`; `UC-PACK-001/OCL-SF-011`.

## 3. Module owner

`MOD-PACK` build/distribution; `MOD-RELEASE` owns PublishedRelease; Security owns signing trust; Safety owns recall.

## 4. Actors

Pack operator, independent approver, Release Manager, Security/Safety reviewers, build/validation services and Agent candidate-only.

## 5. Goal

Create, validate, independently approve, publish and operate immutable offline packs with provenance and controlled rollout.

## 6. Trigger

Published Release needs offline distribution, rebuild/version, rollout change, pause/revoke/retire, key incident or comparison.

## 7. Preconditions

Exact PublishedRelease, approved released assets, permission/SoD, versioned definition/compatibility and audit/signing services.

## 8. Success postconditions

Published OfflinePackRelease has immutable signed manifest, approval/provenance/rollout and observable status.

## 9. Minimum guarantee on failure

No candidate becomes distributed; prior published pack remains immutable; audit explains failed gate.

## 10. Scope and out of scope

In: definition, asset groups, build/status, manifest/assets/compatibility review, approval/publish/lifecycle/rollout/telemetry/incidents/key status/compare. Out: Release approval itself, provider integration and final role mapping.

## 11. Main flow

1. Create/version definition from exact PublishedRelease.
2. Freeze build inputs.
3. Build manifest/assets.
4. Validate integrity/compatibility/size.
5. Submit exact candidate.
6. Independent human approval.
7. Sign/publish/canary.
8. Observe aggregate status.
9. Pause/resume/revoke/retire through authorized commands.

## 12. Alternative flows

Rebuild same semantic release with new pack version/provenance, compare manifests, canary halt, key rotation overlap.

## 13. Exception flows

Draft/unpublished source, missing approval, validation fail, same actor approval, signing unavailable/compromised, rollout threshold fail and audit failure.

## 14. Business Rules

`BR-OFFPACK-*`, `BR-INTEGRITY-*`, `BR-OFFOPS-001..006`, `BR-RECALL-005`.

## 15. Field validation

Exact release/assets/definition/candidate digest, bounded asset groups/size, allowlisted compatibility, approval/rollout/key references and versions.

## 16. Authorization and recent auth

Backend RBAC/SoD; sensitive publish/revoke/recall/key commands need approved step-up mapping. Agent cannot approve/publish/revoke/recall.

## 17. Device requirements

Not applicable for operator commands; test devices/canary report only bounded signed/versioned status.

## 18. Privacy

Dashboards use aggregate/pseudonymous data; masked license/device inspector is purpose-bound/audited; no child PII/raw token.

## 19. Audit

Every definition/build/validation/review/approve/publish/lifecycle/rollout/key/incident/privileged read with actor, versions and correlation.

## 20. UI screens and states

`OCL-O-001..017`, Visual Batch E; Trust Layer, 15-state analysis, human approval pending.

## 21. Data read/write

Read PublishedRelease/assets/policies/telemetry. Write definition/release/rollout/incident/key workflow references and audit/outbox.

## 22. Transaction boundary

Each command/state transition with mandatory audit/outbox atomic. External build/sign work is idempotent workflow with recorded attempts.

## 23. Local atomicity

Build workspace never mutates published artifact; publish routes exact immutable manifest reference.

## 24. Idempotency

All commands require keys/correlation. Same build input returns existing workflow/outcome; changed candidate requires new version.

## 25. Concurrency

Definition/build/approval/publish use expected versions and frozen hashes; lifecycle command races have one committed state.

## 26. API mapping

`API-OCL-OPS-001..012`; all gaps/candidates.

## 27. Event mapping

All OfflinePack build/approve/publish/pause/revoke, rollout, key and integrity incident events.

## 28. Error and recovery

Pack state/validation/signing/audit/permission errors; retry build/sign safely, revise new version, halt rollout or incident containment.

## 29. Telemetry

Build/validation/rollout/download/integrity aggregate metrics, cost/size buckets and operator action outcome; minimal/purpose-bound.

## 30. NFR

Measure build/validation/publish workflow, manifest/pack size, rollout health and incident detection; no unapproved SLA.

## 31. Gherkin

`operator_distribution.feature`: source/gates/SoD/build/publish/lifecycle/rollout/key/compare.

## 32. Negative security

Agent/self approval, draft source, candidate swap after approval, compromised key, unscoped revoke/recall and privileged data export.

## 33. Dependencies

Release/Media/Physical/Safety/Audit/Signing/Telemetry plus approved role matrix.

## 34. Owner Decisions

`OCL-OD-016..021`, `OCL-OD-025`.

## 35. Traceability

`OCL-TR-011`; item coverage `OCL-REQ-180..OCL-REQ-205`.

## 36. Definition of Ready

Canonical roles/SoD, signing profile, rollout policy, telemetry retention and operator Screen IDs approved.

## 37. Definition of Done

No pack distributes without exact immutable inputs, complete validation and independent human approval; every operational action is authorized/audited.
