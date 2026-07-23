# Offline Content & Licensing — Independent BA Review

> Historical BA review snapshot created before Product Owner decisions, formal remediation, Gherkin expansion and visual evidence. Current disposition is `OFFLINE_CONTENT_LICENSING_FINAL_APPROVAL_REVIEW.md`; original findings below are retained for audit.

- Review status: `REVIEW_COMPLETE_WITH_BLOCKERS`
- Reviewed baseline: `OFFLINE-CONTENT-LICENSING-1.0`
- Review type: documentation consistency, security/privacy, UX boundary and traceability
- Reviewer role: independent BA review pass by Codex; this is not Product Owner, architecture, security, privacy, legal or visual approval.
- Production authorization: `NOT_GRANTED`

## 1. Review conclusion

The documentation package is complete enough for Product Owner and specialist review. It distinguishes the six required concepts, covers `OCL-REQ-001` through `OCL-REQ-210`, defines the required state machines, rules, errors, logical data impacts, contract/event gaps, 12 use-case subflows and 13 acceptance suites.

The package must remain `DRAFT_FOR_OWNER_REVIEW`. Owner Decisions, contract changes, implementation design, numeric SLO/SLA values and human visual approval are unresolved gates.

## 2. Critical distinction audit

| Assertion | Result | Evidence |
|---|---|---|
| Release Manifest is not Offline Pack Manifest | PASS | FRS §§3–4; Data Impact Matrix |
| Offline Pack Manifest is not Download Job | PASS | FRS §§3–4; OCL-SF-003/005 |
| Download Job is not Installed Pack | PASS | FRS §§3–7; `download_resume.feature` |
| Installed Pack is not Offline License | PASS | FRS §§3–5; OCL-SF-006/002 |
| Offline License is not Effective Entitlement | PASS | FRS §§3–5; `offline_license.feature` |
| Download complete does not mean active | PASS | FRS §§5–7; `install_activation.feature` |

## 3. Mandatory invariant audit

All 15 mandatory confirmations are present and testable:

1. Offline module does not create `OwnershipRight`.
2. Offline module does not independently decide entitlement.
3. `OfflineLicense` is a derived authorization credential, not ownership.
4. `PublishedRelease` differs from `InstalledPack`.
5. Download completion does not activate a pack.
6. Activation requires valid manifest schema/signature and every required checksum/size/path check.
7. A failed update preserves the prior active/last-known-good generation.
8. Activation is atomic.
9. Child Runtime cannot observe a partial/staging pack.
10. Recall/restriction has precedence over stale cached allow for the affected scope.
11. Device wall clock is not the sole authority.
12. Offline License excludes unnecessary child data.
13. Offline runtime has no generative AI or media provider call.
14. Child Play has no paywall or complex technical error.
15. Content pinned by an active session is not automatically deleted.

## 4. Completeness review

| Area | Result | Notes |
|---|---|---|
| Module boundary | PASS | Owned, referenced and excluded concepts are explicit. |
| Domain model | PASS | Logical model only; no physical schema is asserted. |
| 210 requested behaviors | PASS | One row per behavior in `Use_Case_Coverage_Matrix.csv`. |
| Use-case template | PASS | 12 subflows each contain all 37 required sections. |
| Business rules | PASS | All required prefixes and mandatory rule themes are represented. |
| State machines | PASS | Actor, trigger, guard, side effect, event, audit and invalid behavior are defined. |
| Error catalogue | PASS | All required error codes and response/recovery fields are represented. |
| API/event gaps | PASS | Candidate-only; no OpenAPI or event contract was changed. |
| Acceptance | PASS_WITH_IMPLEMENTATION_GATE | 13 deterministic Gherkin suites exist; production bindings are outside scope. |
| NFR | PASS_WITH_OWNER_GATE | Measurement methods exist; no unapproved number is presented as SLA/SLO. |
| UI inventory | PASS_WITH_VISUAL_GATE | 55 candidate screen/state rows exist; canonical Screen IDs and visual artifacts await Batch A approval. |

## 5. Security and integrity review

Strengths:

- Separate authorization and integrity gates.
- Signed immutable manifest with exact file-set verification before activation.
- Path normalization/traversal and unexpected-file checks.
- Inactive staging generation and compare-and-swap active pointer.
- Monotonic recall/revocation version precedence.
- Trusted-time evidence model that does not rely solely on device wall clock.
- License token, raw signed URL and signing-key material excluded from logs and child surfaces.

Open specialist gates:

- `[OWNER DECISION REQUIRED]` signing/canonicalization algorithm and key-overlap/rotation profile.
- `[OWNER DECISION REQUIRED]` trusted-time and clock-skew profile.
- Security review of device binding, secure storage, rooted/jailbroken signal treatment and key-compromise response.
- Architecture review of platform-specific atomicity and crash recovery.

## 6. Privacy and child-safety review

The design minimizes the license to opaque subject/device/pack/source/scope and version/time claims. It excludes child nickname, birth date, activity history, contact/payment data, exact location and unrestricted device fingerprint. Aggregate telemetry must not reconstruct child activity.

Child Runtime consumes only child-safe availability outcomes. It does not display price, upsell, license/signature/checksum/provider details, recall technical detail or complex recovery steps. Technical and commerce handling requires Parent Mode.

Open gates: Privacy review of telemetry retention/linkability and any future school-license behavior; Product Owner/legal/safety approval of recall copy and severity handling.

## 7. UX and Active Playbook review

`Screen_States.csv` provides the requested 34 Parent, 4 Child and 17 Operator candidates and allocates them to Visual Batches A–E. This BA pass intentionally does not create screen requirements, prototypes, PNGs or `screen-manifest.json`, because the approved plan stops before the separate Visual Batch A gate.

Human visual approval remains `PENDING`. AI review must not mark any visual baseline approved.

## 8. Traceability review

- `Use_Case_Coverage_Matrix.csv` supplies exact item-level coverage for `OCL-REQ-001..210`.
- `Offline_Content_Licensing_Traceability.csv` links requirement ranges to subflow, concepts, rule groups, states, proposed API/event gaps, error groups, screen scope, acceptance features and NFRs.
- Contract mappings remain `GAP/PROPOSED`; this task did not create or modify OpenAPI, JSON Schema or canonical events.
- Existing canonical `PackActivated` denotes entitlement/physical-claim activation and is explicitly not reused for device atomic activation; `InstalledPackActivated` remains a candidate name pending a versioned contract task.

## 9. Blocking decisions

Implementation remains blocked by unresolved entries in `Owner_Decision_Gaps.csv`, including license duration/grace, device/pack/storage limits, network/background/download policy, update/rollback retention, recall active-session actions, trusted time, rooted/jailbroken-device signal treatment, signing/key rotation, storage/CDN/compression/quality choices, telemetry retention, minimum app version and school-license support.

Visual implementation remains blocked until the Product Owner approves the Visual Batch A plan and canonical screen IDs/states/copy sources.

## 10. Required next approvals

1. Product Owner reviews FRS, Business Rules and Owner Decision gaps.
2. Entitlement owner validates Offline License issuance/refresh/revocation boundary.
3. Release/Media owners validate Published Release and asset/manifest projections.
4. Security/Architecture/Privacy reviewers decide the specialist gates.
5. Contract task versions OpenAPI/JSON Schema/events after approval.
6. Product Owner approves Visual Batch A before any prototype or render is produced.

## 11. Scope compliance

No production code, OpenAPI, JSON Schema, database migration, RLS, storage/CDN/provider integration, package manifest or lockfile was changed by this BA package.
