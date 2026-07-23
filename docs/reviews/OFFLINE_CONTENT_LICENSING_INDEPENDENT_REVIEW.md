# Offline Content & Licensing — Independent Review

> Historical review snapshot. Findings below describe the candidate before the approved remediation work. Current disposition and closure evidence are in `OFFLINE_CONTENT_LICENSING_REVIEW_RESOLUTION.md` and `OFFLINE_CONTENT_LICENSING_FINAL_APPROVAL_REVIEW.md`; this file is retained without erasing the original independent findings.

- Review date: `2026-07-23`
- Review result: `REVIEW_COMPLETE_WITH_BLOCKERS`
- Approval result: `NOT_APPROVED`
- Reviewed candidate: `OFFLINE-CONTENT-LICENSING-1.0`
- Review roles: Senior Offline Architect; Mobile Reliability Reviewer; Content Security Reviewer; BA Reviewer; Child-Safety Reviewer
- Review scope: Offline Content & Licensing only
- Production authorization: `NOT_GRANTED`
- Product decisions changed by this review: `NONE`
- FRS changes made by this review: `NONE`

## 1. Executive conclusion

The package passes the conceptual context audit:

```text
Release Manifest
        !=
Offline Pack Manifest
        !=
Download Job
        !=
Installed Pack
        !=
Offline License
        !=
Effective Entitlement
```

The FRS also states the essential ownership, entitlement, integrity, atomicity, recall, privacy and child-safety invariants correctly.

The module is nevertheless **not ready for approval or production implementation**. The formal state artefacts do not consistently preserve the conceptual distinctions, production contracts remain unresolved, key-compromise handling is incomplete, acceptance and traceability overstate coverage, and all user-facing visual evidence is still unstarted.

Finding count:

| Severity | Count |
|---|---:|
| `BLOCKER` | 3 |
| `MAJOR` | 10 |
| `MINOR` | 2 |
| `OBSERVATION` | 6 |

## 2. Baseline and evidence reviewed

Repository evidence at review time:

| Item | Value |
|---|---|
| Git root/worktree | `C:/Users/Admin/.codex/worktrees/29d4/dynamic-phygital-card-platform` |
| Worktree HEAD | detached at `8a7763017331f7a8269008406fe4ab330d4dc0c7` |
| Current local `master` | `a94c671f355b78aa2cd3e5f4ef8f448b931764f5` |
| FRS fallback revision named in §2 | `master/a1b010c` |

Primary module evidence:

- `docs/requirements/04_offline_content_licensing/Offline_Content_Licensing_FRS.md`
- `docs/requirements/04_offline_content_licensing/Offline_License_Model.md`
- `docs/requirements/04_offline_content_licensing/Download_Install_Update_Model.md`
- `docs/requirements/04_offline_content_licensing/Integrity_and_Signing_Requirements.md`
- `docs/requirements/04_offline_content_licensing/Storage_and_Eviction_Policy.md`
- `docs/requirements/04_offline_content_licensing/Pack_Compatibility_Model.md`
- all module CSV matrices, 12 use-case subflow documents, 13 Gherkin feature files and module traceability
- approved Identity & Household and Ownership & Entitlement baselines
- Catalogue/Order/Payment documentation decision and its FRS status
- canonical business rules, permission/state/error/screen catalogues, OpenAPI, JSON Schemas, events, data dictionary, threat model, test catalogue, release/media material and relevant ADRs
- Active Playbook Calm Wonder standard, Screen Design Deliverable Contract and `active-playbook-screen-design` review rules

The review used current repository evidence where it differed from the fallback revision named by the candidate FRS. No production API, database, provider or runtime was invoked.

## 3. `BLOCKER` findings

### OCL-IR-B001 — Safety, security and platform decisions required for executable behavior remain unresolved

**Evidence**

- The FRS is `DRAFT_FOR_OWNER_REVIEW`; Security, Architecture and Privacy reviewers are `UNASSIGNED`.
- `Owner_Decision_Gaps.csv` contains 23 entries with `OWNER_DECISION_REQUIRED`.
- The unresolved set includes trusted time and degraded behavior (`OCL-OD-003`), critical recall action during an active session (`OCL-OD-014`), signing/canonicalization (`OCL-OD-016`), key rotation/root trust (`OCL-OD-017`), operator separation of duties (`OCL-OD-018`), minimum-safe-version authority (`OCL-OD-023`), transport/concurrency (`OCL-OD-010`, `OCL-OD-011`, `OCL-OD-025`) and platform atomic storage behavior.
- `Business_Rules.csv` still has rules in `DRAFT_FOR_SECURITY_REVIEW`, `DRAFT_FOR_OWNER_REVIEW` and `DRAFT_OWNER_DECISION_REQUIRED`.

**Risk**

Different implementations could make incompatible decisions about when an offline license is usable, when an active child session must stop, which key is trusted, which rollback target is safe, who may approve a high-risk action and how multiple download jobs contend. These are authorization and child-safety semantics, not implementation details.

**Closure evidence required**

Explicit decisions and accountable specialist review records must exist before executable contracts or production behavior are authorized. This review does not select any option.

### OCL-IR-B002 — No complete production-authoritative contract set exists for the module

**Evidence**

- `Contract_Gap_Matrix.csv` records ten unresolved contract gaps.
- The canonical Release Manifest schema has asset digests but no signature/canonicalization envelope, while the business rule requires a signed immutable release manifest.
- The current Offline Pack Manifest schema has file size/checksum and an Ed25519 envelope, but deterministic canonicalization, manifest digest, minimum-safe-version, recall/revocation version and compatibility evolution remain undecided.
- Download Job, Installed Pack registry/generation, trusted-time evidence, recall distribution/reconciliation and session pinning have no canonical behavioral contract.
- Ownership/Entitlement OpenAPI 1.2 and its Offline License event schemas are explicitly candidate contracts; they are not a released Offline module contract.
- `API_Gap_Matrix.csv` remains entirely `GAP`; `Event_Matrix.csv` remains candidate-only.

**Risk**

Prose alone cannot guarantee compatible signing input, safe rollback protection, atomic registry recovery, revocation monotonicity, event replay or client/server compatibility. Implementing before the contract gate risks incompatible clients and unverifiable security behavior.

**Closure evidence required**

A separately authorized, versioned contract task must reconcile schemas, APIs, local behavioral ports and events, with compatibility and rollback analysis. Existing released contracts must not be changed in place.

### OCL-IR-B003 — User-facing and child-facing visual evidence is not reviewable

**Evidence**

- `Screen_States.csv` contains 55 candidate rows; all 55 use `PROVISIONAL_PENDING_SCREEN_CATALOGUE` and all 55 are `NOT_STARTED`.
- No row provides a complete 15-state applicability matrix with reason for every state.
- There are no module screen requirements, runnable prototypes/components, deterministic PNGs, `screen-manifest.json` files, accessibility reviews, trust reviews, child-safety visual reviews or ethical-conversion reviews.
- Human visual approval remains `PENDING_NOT_STARTED`.

**Risk**

Text rules prohibit paywall, upsell, technical jargon, urgency and child pressure, but actual copy, hierarchy, focus order, error presentation, permissions, large text and reduced-motion behavior cannot be independently verified. Dark-pattern absence cannot be concluded from an inventory row.

**Closure evidence required**

The separate visual gate must establish canonical Screen IDs and complete the Active Playbook deliverable chain, followed by human review. This finding does not authorize prototype or visual production.

## 4. `MAJOR` findings

### OCL-IR-M001 — Contract baseline reconciliation is internally inconsistent

**Evidence**

- FRS §2 names `master/a1b010c` as its audited fallback while current local `master` is `a94c671`.
- The older fallback already contains candidate `contracts/openapi/ownership-entitlement-1.2.yaml` with request, status, refresh, revoke, expire, artifact and lineage surfaces.
- `Contract_Gap_Matrix.csv` acknowledges the Ownership candidate 1.2 documentation, but `API_Gap_Matrix.csv` describes Offline License capabilities only as absent from OpenAPI 1.1.
- Current candidate events are `OfflineLicenseIssued`, `OfflineLicenseReplaced`, `OfflineLicenseRevoked` and `OfflineLicenseStateChanged`; the module matrix instead uses `OfflineLicenseRefreshed` and omits `OfflineLicenseStateChanged`.

**Impact**

The API/event gap plan can duplicate an existing candidate, choose a conflicting event name or omit a required compatibility mapping.

**Required resolution**

Reconcile every gap against an explicitly identified current canonical and candidate contract revision. Do not treat candidate 1.2 as released, but do not report it as nonexistent.

### OCL-IR-M002 — Download Job lifecycle crosses the transport/install boundary

**Evidence**

- FRS §6.1 defines `DOWNLOADED` as a terminal transport outcome and explicitly says it is not installed, verified, active or licensed.
- `Download_Install_Update_Model.md` also separates Transport, Verification, Installation and Activation.
- `State_Transitions.csv` has no `DOWNLOADED` state. It moves `DOWNLOAD_JOB` through `VERIFYING`, `READY_TO_INSTALL`, `INSTALLING` and only then `COMPLETED`.
- The Download Job therefore starts install materialization and closes after an install handoff, although its declared boundary is temporary byte transport.

**Impact**

Implementers and telemetry consumers can interpret `COMPLETED` as transport completion, install completion or activation readiness. This weakens the required distinction between Download Job and Installed Pack.

**Required resolution**

One authoritative lifecycle and completion meaning must be selected through requirement review. The resolution must retain separate transport receipt, verification, installation and activation identities.

### OCL-IR-M003 — Installed Pack and Installed Pack Version lifecycles are inconsistent and rollback has a formal dead end

**Evidence**

- FRS §6.2 assigns `STAGED -> VERIFYING -> VERIFIED -> ACTIVATING -> ACTIVE -> SUPERSEDED/RETAINED_LKG/...` to Installed Pack.
- `Download_Install_Update_Model.md` assigns staged materialization to `InstalledPackVersion` and the active pointer to `InstalledPack`.
- `State_Transitions.csv` assigns `NOT_INSTALLED`, `INSTALLING`, `ACTIVE`, `UPDATE_AVAILABLE`, `UPDATING`, `SUSPENDED`, `REVOKED`, `CORRUPT`, `ROLLBACK_AVAILABLE` and `REMOVED` to `INSTALLED_PACK`.
- There is no `ROLLBACK_AVAILABLE -> ACTIVE` transition. `PACK_UPDATE_PLAN -> ROLLED_BACK` exists only after that update plan was already `ACTIVATED`, so it does not model the general rollback flow described in `rollback.feature`.

**Impact**

A slot-level aggregate, immutable generation and update plan may be implemented as one mutable record. The formal matrix cannot complete several documented rollback paths.

**Required resolution**

Clarify aggregate ownership for logical pack slot, immutable generation, active pointer and rollback plan, then provide a closed transition model without changing the Product Owner’s rollback policy.

### OCL-IR-M004 — Crash recovery and recall/activation races are described but not closed in the formal transition model

**Evidence**

- Prose and Gherkin require durable crash recovery and pre-commit safety revalidation.
- `State_Transitions.csv` has no explicit restart/reconcile transitions from Download Job `INSTALLING`, Installed Pack `INSTALLING` or Pack Update Plan `ACTIVATING`.
- `DOWNLOAD_JOB -> FAILED` has no retry or replacement transition although the FRS models `FAILED_RETRYABLE -> QUEUED`.
- No Pack Update Plan transition explicitly consumes a newer recall/revocation while the target is `VERIFIED`, `WAITING_FOR_ACTIVATION` or `ACTIVATING`.
- `INSTALLED_PACK` can move from `UPDATING` directly to `REVOKED`, without distinguishing whether the revoke affects the old active generation, the target generation or only one capability.

**Impact**

After a crash or concurrent recall, two conforming implementations may resolve different active states or apply a revoke to the wrong generation.

**Required resolution**

The authoritative transition artefact must model recovery/reconciliation and exact-scope race outcomes around the durable compare-and-swap boundary.

### OCL-IR-M005 — Key rotation and key-compromise handling is not an executable workflow

**Evidence**

- `Integrity_and_Signing_Requirements.md` requires versioned public-key trust, bounded overlap, separate key activation/retirement and compromise impact analysis.
- There is no Signing Key, Trust Metadata or Integrity Incident state machine in `State_Transitions.csv`.
- `API-OCL-OPS-011` is a single generic “Rotate signing key” gap and does not distinguish propose, approve, activate, overlap, retire, revoke, compromise and root-trust reconciliation.
- Candidate events are only `SigningKeyStateChanged` and `IntegrityIncidentChanged`.
- No Gherkin scenario covers key rotation, unknown/retired/compromised keys, overlap verification, compromise containment or root-trust recovery.

**Impact**

Rotation could invalidate healthy installed packs, while compromise could leave a revoked key trusted or permit stale metadata to restore it.

**Required resolution**

Security and Architecture must approve a workflow and testable transition/contract model. This review does not choose an algorithm, custody provider, interval or overlap duration.

### OCL-IR-M006 — API and event gap inventories are not complete enough for implementation planning

**Evidence**

- `OCL-GAP-003` calls for Download Job query/command behavior, but the API matrix lists only create intent and refresh references; it does not classify status, pause, resume and cancel as server API, device-local contract or explicitly not applicable.
- A generic “Report installed-pack state” does not identify idempotent install, activation, rollback, health and removal acknowledgement/failure semantics.
- There is no explicit key-compromise/root-trust reconciliation capability.
- Event candidates omit download resumed/cancelled/failed, install or activation failed, rollback failed, pack removed and Offline License state/replacement alignment.
- Producers such as `DEVICE_OR_ENT_SERVICE` and `MOD_ENT_OR_SAFETY` do not establish one authoritative producer or event ownership rule.

**Impact**

Retry, recovery, audit and reconciliation paths may have no stable command/query/event contract, despite being required by the use cases.

**Required resolution**

The gap inventory must either list each capability/event or explicitly classify it as local-only, audit-only, derived projection or not applicable, with owner and idempotency semantics.

### OCL-IR-M007 — Gherkin coverage is broad but incomplete for the documented security and concurrency claims

**Evidence**

The package has 13 features and 81 scenario definitions, covering primary happy, alternative and negative paths. It has no scenario for:

- key rotation, compromise, unknown key, retired key or overlap;
- Offline License wrong audience, wrong pack/capability scope, forged scope or stale key;
- clock-forward anomaly, reboot/reset of monotonic evidence or conflicting time evidence;
- download pause/cancel and download concurrency policy;
- recall/revoke racing with activation compare-and-swap;
- reservation loss during verify/install;
- general rollback/startup recovery transition closure.

**Impact**

The Definition of Done and traceability imply security and recovery completeness that the executable acceptance specification does not yet demonstrate.

**Required resolution**

Add scenario-level coverage after the relevant Owner/Security decisions exist. This review does not invent the expected outcome for unresolved policies.

### OCL-IR-M008 — Traceability reports completion more strongly than the evidence supports

**Evidence**

- All 210 coverage rows are marked `COVERED`, but map only to a feature filename, not a stable scenario/criterion ID.
- All 16 trace rows are `DRAFT_COMPLETE`.
- `OCL-TR-012` maps signing key and compromise response to `security_negative.feature`, which contains no key-lifecycle or compromise scenario.
- Traceability uses `OfflineLicenseRefreshed`, which does not match the existing candidate `OfflineLicenseReplaced`.
- Screen links point to provisional candidate keys with no screen requirement or visual evidence.

**Impact**

A reviewer cannot prove that each requirement is asserted by a specific acceptance scenario or that each visual/security claim has evidence.

**Required resolution**

Trace statuses must distinguish inventory coverage from verified scenario/contract/visual coverage and use stable evidence identifiers.

### OCL-IR-M009 — Media, Linker and Play boundaries are stated as rules but not represented as versioned integration contracts

**Evidence**

- Release and Entitlement ownership are explicit in the concept table.
- Media and Linker appear mainly through the statement that offline runtime uses released local Linker/media data.
- No gap explicitly defines how a released Linker projection is identified, versioned and bound to the Offline Pack Manifest.
- No gap defines how immutable Media master/derivative provenance, codec/variant selection and pack asset identity relate without letting the offline pack become the Media system of record.
- Session pinning is recorded as a gap, but the Play-to-Pack snapshot/lease handshake has no authoritative local contract.

**Impact**

The device could combine a valid pack with a mismatched Linker projection or media variant, or cleanup could race Play despite both modules individually following their own rules.

**Required resolution**

The future contract plan must identify ownership and version linkage at the Media, Linker and Play boundaries. It must preserve released-only behavior and prohibit runtime generation/provider calls.

### OCL-IR-M010 — The critical recall decision is cross-referenced to the wrong Owner Decision

**Evidence**

- FRS §8 states that active-session recall severity/action is `[OWNER DECISION REQUIRED: OCL-OD-004]`.
- `OCL-OD-004` concerns inherited Offline License TTL by source.
- The actual critical recall/active-session decision is `OCL-OD-014`.

**Impact**

Reviewers could approve the TTL item while the safety action remains unresolved, or miss the actual safety gate.

**Required resolution**

The decision trace must be corrected through a documentation change authorized outside this independent review.

## 5. `MINOR` findings

### OCL-IR-N001 — Error recovery fields exist, but several retry semantics are not operationally precise

**Evidence**

- All 57 error rows contain a recovery path and support-case classification.
- Retryable errors do not define retry owner, bounded attempt policy, backoff source or terminal escalation rule.
- `DOWNLOAD_CANCELLED` is `retryable=YES`, although recovery logically requires a new intent/job rather than retrying the cancelled lineage.
- `MANIFEST_SCHEMA_INVALID` tells the parent to “Tải lại later”; an immutable invalid manifest normally requires a corrected version or refreshed trustworthy source, not blind repetition.

**Impact**

Clients may create retry loops or present ineffective recovery.

**Required resolution**

Future contract/UX work should distinguish retry same attempt, resume same lineage, create replacement intent, wait for corrected release and contact support. No retry number or duration is selected here.

### OCL-IR-N002 — Catalogue baseline status is not described precisely

**Evidence**

- The Catalogue/Order/Payment FRS metadata remains `DRAFT_FOR_OWNER_REVIEW`.
- A separate Product Owner decision marks it `APPROVED_FOR_DOCUMENTATION_BASELINE`.
- Offline FRS source precedence refers to the Catalogue/Order/Payment FRS without stating that the approval authority is the separate documentation decision and not production approval.

**Impact**

Readers may treat a documentation baseline as a production-approved FRS.

**Required resolution**

Future documentation should cite the exact decision status and scope without changing the approved commerce facts.

## 6. `OBSERVATION` findings

### OCL-IR-O001 — The six required concepts are correctly distinguished at the conceptual boundary

FRS §§3–4 gives each concept a separate owner, purpose and “is not” definition. It also calls out that canonical `PackActivated` is a physical claim/entitlement event and must not be reused for device Installed Pack activation. Formal state inconsistencies are covered by `OCL-IR-M002` and `OCL-IR-M003`.

### OCL-IR-O002 — Ownership and entitlement boundaries align with the approved prior baseline

The module does not create, transfer or delete `OwnershipRight`; it consumes an Effective Entitlement decision owned by `MOD-ENT`. Offline License is a derived signed credential, not ownership, a Household grant, a download URL or pack integrity evidence.

### OCL-IR-O003 — License minimization and binding are appropriately conservative

The logical claims include opaque subject, device, source, pack/capability scope, expiry, policy/authorization/revocation versions, audience, issuer, key/schema and lineage. Child nickname/history, exact birth data, contacts, payment data, activation secrets, precise location and unrestricted device fingerprint are forbidden.

### OCL-IR-O004 — Integrity, atomic activation and old-version retention invariants are strong

The requirement verifies schema/version/signature before trusting asset descriptors, validates every required file size and checksum, writes only to staging, exposes only an immutable active snapshot and commits the active pointer atomically. A failed update must preserve the prior active/LKG version.

### OCL-IR-O005 — Child-safety runtime rules are explicit

The text and Gherkin prohibit generative AI/provider calls, paywall/upsell, complex technical error, autoplay, score/shame states and partial-pack visibility. Offline fallback reaches `SCREEN_HANDOFF`, and active-session content is pinned against deletion. Visual verification remains blocked by `OCL-IR-B003`.

### OCL-IR-O006 — NFRs do not invent numeric SLA/SLO values

All 18 metrics are marked as measurement-required or proposed-pilot-target pending benchmark and approval. Device floor, pack classes, concurrency, storage, trusted time, rollback objective and telemetry retention remain explicit decisions. Agent permissions also deny approval, publish, revoke, recall and key actions.

## 7. Thirty-control review matrix

Legend:

- `PASS`: requirement evidence is clear at documentation level.
- `PARTIAL`: principle exists, but a finding prevents complete verification.
- `FAIL`: required evidence/workflow is absent or internally inconsistent.
- `NOT VISUALLY VERIFIABLE`: textual rule exists but visual evidence does not.

| # | Control | Result | Finding/evidence |
|---:|---|---|---|
| 1 | Boundary with Entitlement, Release, Media, Play and Linker | `PARTIAL` | Release/Entitlement are clear; Media/Linker/Play contract linkage is incomplete (`M009`). |
| 2 | License device/pack/expiry/revocation scope | `PASS` | `Offline_License_Model.md` and `BR-OFFLIC-004`. |
| 3 | No unnecessary ChildProfile PII in license | `PASS` | Explicit forbidden-claim list; no child nickname/history/exact birth data. |
| 4 | Manifest schema/version/signature | `PARTIAL` | Requirement is clear; production signature/canonicalization contracts remain blocked (`B002`). |
| 5 | Asset size/checksum | `PASS` | Required per asset and tested before activation. |
| 6 | Download resume/idempotency/concurrency | `PARTIAL` | Resume/idempotency are strong; concurrency decision and formal lifecycle/API coverage remain open (`B001`, `M002`, `M006`, `M007`). |
| 7 | Storage reservation and recovery | `PARTIAL` | Safe principles and tests exist; quota/eviction/LKG policy and reservation-loss coverage remain open (`B001`, `M007`). |
| 8 | Atomic install/activation | `PASS` | Durable compare-and-swap and receipt requirement are explicit; implementation contract remains gated. |
| 9 | Crash recovery | `PARTIAL` | Prose/Gherkin cover key cases; formal transitions do not (`M004`). |
| 10 | Old active version retained until new succeeds | `PASS` | Explicit invariant and update/activation scenarios. |
| 11 | Update/rollback never targets revoked/recalled content | `PASS` | Exact recall/minimum-safe/authorization guards and negative scenarios. |
| 12 | Recall outranks cached access | `PASS` | Explicit precedence and reconnect scenario. |
| 13 | Offline runtime calls no AI/provider | `PASS` | Explicit rule and Gherkin. |
| 14 | Child Play has no paywall/technical jargon | `NOT VISUALLY VERIFIABLE` | Text/Gherkin pass; visual gate is absent (`B003`). |
| 15 | `SCREEN_HANDOFF` works offline | `PASS` | Runtime and child fallback Gherkin. |
| 16 | No autoplay | `PASS` | Business rule and Gherkin. |
| 17 | Device clock tamper handled reasonably | `PARTIAL` | Wall clock is not trusted alone and rollback cannot extend expiry; exact trusted-time/degraded policy and broader tests are open (`B001`, `M007`). |
| 18 | Key rotation/compromise workflow | `FAIL` | No executable state/API/test workflow (`M005`). |
| 19 | Errors have recovery | `PARTIAL` | Every error has a recovery path; retry semantics need precision (`N001`). |
| 20 | State machine has no dead end/race | `FAIL` | Download retry, rollback and crash/recall transitions are incomplete (`M002`–`M004`). |
| 21 | API/event gaps are complete | `FAIL` | Baseline reconciliation and several capability/event gaps remain (`M001`, `M006`). |
| 22 | Gherkin covers happy/alternative/negative/security | `PARTIAL` | Broad coverage exists; documented security/concurrency cases are missing (`M007`). |
| 23 | Visual states cover loading/error/offline/permission | `FAIL` | Candidate focus lists are not 15-state matrices and no visual evidence exists (`B003`). |
| 24 | No dark pattern or upsell | `NOT VISUALLY VERIFIABLE` | Text prohibits both; no prototype/render/copy evidence (`B003`). |
| 25 | No invented data or SLA | `PASS` | No binding numeric target is invented; NFR gates are explicit (`O006`). |
| 26 | Operator/Agent permissions are not overbroad | `PARTIAL` | Agent is correctly denied; operator role/action mappings and SoD remain Owner decisions (`B001`). |
| 27 | Audit/provenance is complete | `PARTIAL` | Requirements are strong; missing/ambiguous failure and reconciliation contracts prevent full proof (`B002`, `M006`). |
| 28 | Traceability is complete | `FAIL` | Coverage/status claims exceed scenario/contract/visual evidence (`M008`). |
| 29 | NFR measurement/decision labels are correct | `PASS` | 18 metrics distinguish measurement from approval. |
| 30 | No contradiction with the three prior modules | `PARTIAL` | No core Identity/Ownership/Commerce fact is contradicted; contract reconciliation and Catalogue status wording remain (`M001`, `N002`). |

## 8. Mandatory invariant confirmation

At requirement level, the review confirms:

1. Offline module does not create `OwnershipRight`.
2. Offline module does not independently decide entitlement.
3. `OfflineLicense` is derived authorization, not ownership.
4. Published Release differs from Installed Pack.
5. Download completion does not mean the pack is active.
6. A pack becomes active only after manifest schema/signature and all required asset size/checksum/path checks pass.
7. A new update does not destroy the old active version before successful verification and activation.
8. Pack activation is atomic.
9. Child Runtime must not see a partial/staging/quarantined pack.
10. Effective recall/restriction outranks stale cached entitlement/license allow for the affected scope.
11. Device wall clock is not trusted as the sole time authority.
12. Offline License excludes unnecessary child data.
13. Offline runtime contains no generative AI or provider route.
14. Child Play must not show paywall, upsell or complex technical errors.
15. Content used by an active session must not be deleted automatically.

These confirmations do not override the blockers and do not constitute approval.

## 9. Independent review disposition

- Product approval: `NOT GIVEN`
- Architecture approval: `NOT GIVEN`
- Security approval: `NOT GIVEN`
- Privacy approval: `NOT GIVEN`
- Child-safety visual approval: `NOT GIVEN`
- Human visual baseline approval: `NOT GIVEN`
- Production implementation authorization: `NOT GIVEN`

No FRS, Owner Decision, OpenAPI, JSON Schema, database, RLS, application code, provider integration or existing test artefact was modified by this review.
