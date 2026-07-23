# UC-PACK-001 / OCL-SF-012 — Security, Signing-Key & Integrity Incident

## 1. Metadata

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; SECURITY_REVIEW_PASSED`

## 2. Capability, Feature and Use Case ID

`CAP-08;CAP-15;CAP-17`; `SEC-001;PACK-001`; `UC-PACK-001/OCL-SF-012`.

## 3. Module owner

`MOD-SECURITY` owns incident/key authority; `MOD-PACK`, Release, Entitlement and Safety apply approved exact effects.

## 4. Actors

Security operator/independent approver, signing service, incident commander, device verifier, Release/Safety workflows and Agent report-only.

## 5. Goal

Detect, contain, investigate and recover from manifest/asset/key/update integrity compromise without unauthorized rights or content mutation.

## 6. Trigger

Signature/checksum/path anomaly, repeated verification failure, key compromise, rollback/freeze/mix-and-match signal or suspicious license replay/clock/device behavior.

## 7. Preconditions

Authenticated evidence source, bounded safe evidence, exact affected refs/version and incident/audit services.

## 8. Success postconditions

Incident state/scope/actions are durable; affected distribution/key/license/device state is contained through approved commands; recovery version available or safe fallback.

## 9. Minimum guarantee on failure

Fail closed for affected new activation/use; no private key/token/child data leak; unrelated content and ownership provenance remain.

## 10. Scope and out of scope

In: detection, incident lifecycle, key proposal/rotation/revoke, impact links and device reconciliation. Out: selecting KMS/provider/algorithm and legal notification content.

## 11. Main flow

1. Validate/deduplicate detection.
2. Open/triage incident.
3. Determine exact pack/release/key/device scope.
4. Apply approved containment: pause/revoke/recall/key transition.
5. Publish replacement trust/pack state.
6. Reconcile devices/acknowledgements.
7. Monitor and close with audit/provenance.

## 12. Alternative flows

False positive closes with evidence; key rotation within planned overlap; only one pack version affected; clean rebuild/new release.

## 13. Exception flows

Forged report, insufficient scope evidence, audit/signing unavailable, concurrent rotation/compromise, stale device, no safe replacement or legal hold.

## 14. Business Rules

`BR-INTEGRITY-*`, `BR-OFFOPS-003..005`, `BR-RECALL-*`, `BR-OFFLIC-005..007`.

## 15. Field validation

Opaque incident/evidence/key/pack/release refs, allowlisted severity/action, hash/version/time, no raw secrets/unbounded attacker input.

## 16. Authorization and recent auth

Purpose-bound Security dual-control for production key/revoke actions; Incident Commander/Safety exact authority. Agent/Support cannot approve.

## 17. Device requirements

Detect/report safe category, trust-key metadata updates, versioned revoke/recall sync, quarantine and acknowledgement.

## 18. Privacy

Minimize device/actor data, prohibit child/profile/session history, precise location, raw license token, private key and unredacted malicious payload.

## 19. Audit

Every evidence access, scope/version decision, approval, containment/recovery, device acknowledgement and closure; append-only/legal hold compatible.

## 20. UI screens and states

Operator `OCL-O-009`, `OCL-O-012..017`; Parent only approved impact guidance; Child sees safe fallback/stop.

## 21. Data read/write

Read integrity receipts/telemetry/key/release/pack/license/device aggregates. Write IntegrityIncident/key/revoke/recall workflow refs and audit/outbox.

## 22. Transaction boundary

Incident transition and audit/outbox atomic. Each containment command has its own atomic domain boundary and correlation.

## 23. Local atomicity

Device trust update/quarantine/status changes do not expose a half-trusted pack; active safe/LKG preserved where policy permits.

## 24. Idempotency

Same detection/event/version deduplicates; containment retries return committed outcomes.

## 25. Concurrency

Compromise revoke beats planned rotation; higher incident/recall/revocation version wins; approved overlap handles unaffected old pack verification.

## 26. API mapping

`API-OCL-FAM-010..013`, `API-OCL-OPS-008..011`; gaps.

## 27. Event mapping

`PackIntegrityFailed`, `IntegrityIncidentChanged`, `SigningKeyStateChanged`, pack/license/revoke/recall/ack events.

## 28. Error and recovery

Signature/integrity/audit/revoke/recall/fallback errors; contain, retry authorized command, replacement/new release, support/incident escalation.

## 29. Telemetry

Failure/incident/severity/scope/key-version/action/ack buckets; restricted access/retention; no sensitive payload.

## 30. NFR

Measure detection-to-containment, affected-device convergence and false-positive rate; targets require Security/Operations decision.

## 31. Gherkin

`security_negative.feature` plus key/incident scenarios in `operator_distribution.feature`.

## 32. Negative security

Agent/self approval, key extraction/logging, forged/stale recall, scope broadening, downgrade/freeze/mix, path/resource exhaustion and evidence injection.

## 33. Dependencies

Threat Model, signing trust, Release/Safety/Entitlement/Pack/Audit/Incident runbooks and device sync.

## 34. Owner Decisions

`OCL-OD-003`, `OCL-OD-014..021`.

## 35. Traceability

`OCL-TR-012`; item coverage `OCL-REQ-206..OCL-REQ-210`.

## 36. Definition of Ready

Incident/key authority, evidence model, containment actions, retention/legal notification and safe replacement paths approved.

## 37. Definition of Done

Compromise scenarios fail closed, preserve unaffected rights/content, expose no secrets/child data and have complete authorized audit/recovery evidence.
