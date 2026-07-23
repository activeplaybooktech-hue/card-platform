# Identity & Household Requirement Baseline

- Status: `APPROVED`
- Baseline: `IDENTITY-HOUSEHOLD-1.1`
- Approved by: `Product/Security/UX Owner via task directive`
- Approval date: `2026-07-17`
- Scope: `UC-FAM-001`, `UC-FAM-002`, `UC-FAM-003`
- Review source: `docs/reviews/Identity_Household_Independent_Review.md`

Revision 1.1 incorporates the approved `OD-001..006`, `OD-065..067`, `ODG-007`, `ODG-009`, `ODG-010` and `ODG-013..015` decisions recorded on 2026-07-17. Decisions explicitly listed as deferred in that record remain outside this release; unrelated open decisions are not production behaviour.

## Status vocabulary

| Status | Meaning |
|---|---|
| `INVENTORIED` | An item has been indexed; no detailed requirement is implied. |
| `REQUIREMENT_DRAFTED` | A testable requirement exists but approval or dependencies remain. |
| `REQUIREMENT_APPROVED_WITH_BLOCKERS` | The requirement baseline is approved; named Owner Decisions still block affected behaviour. |
| `REQUIREMENT_APPROVED` | Product/security requirement and its named contract dependencies are approved for the stated baseline. |
| `IMPLEMENTED_BACKEND_ONLY` | The approved backend task is implemented and verified; UI and production operational gates are tracked separately. |
| `PARTIAL_RELEASED_BOUNDARY` | A released contract/runtime subset exists, while an explicitly named operation or downstream workflow remains outside the completion claim. |
| `DEFERRED_OWNER_DECISION` | The behaviour is outside the approved runtime slice and remains blocked by its named decision/task. |
| `EVIDENCE_COMPLETE` | Required tests and deterministic evidence exist and pass. |
| `HUMAN_APPROVED` | A designated human approved visual evidence. Codex cannot assign this status. |

Counting 15 screen states means only that applicability was inventoried. It is not evidence of reachability, implementation, rendering or approval.

## Canonical requirement sources

- `Identity_Household_FRS.md` is the module FRS for baseline 1.1.
- `UC-FAM-001_adult_account_lifecycle.md`, `UC-FAM-002_household_care_circle.md` and `UC-FAM-003_device_session_trust.md` in this directory are the only canonical Use Case files for these IDs.
- Superseded `0.1`/`DRAFT` copies under `use-cases/` were removed during the backend documentation close-out. A second file with the same Use Case ID must not be introduced.
- Canonical acceptance paths are under `tests/acceptance/01_identity_household/`.
- OpenAPI 1.1, released event/error/state/data artifacts and `tasks/identity_household/TRACEABILITY_UPDATE.md` provide implementation trace; they do not approve UI or visual baselines.

Backend tasks `TASK-IH-BE-001..005` are `IMPLEMENTED_BACKEND_ONLY`. Production provider adapters, operational outbox delivery/rate limiting, mobile UI and human visual approval remain independent gates.

## Command contract

Every POST command requires `Idempotency-Key` and `X-Correlation-ID`. The server scopes an idempotency record to authenticated actor, command type and target resource, stores a canonical payload fingerprint and returns the original status/body for an identical replay. Reuse with a different fingerprint returns `IDEMPOTENCY_KEY_REUSED`. In-progress duplicates return a deterministic retryable response. Keys, fingerprints and responses must not contain secrets or raw child data.

Commands use optimistic version checks or an equivalent database guard. A stale write returns `STALE_RESOURCE_VERSION` without partial side effects. Uniqueness constraints protect one-time invite consumption, household creation, membership, child-profile creation and device registration. The losing concurrent command returns the committed result for an identical replay or a domain conflict for a different intent.

## Transaction and outbox contract

The following changes are atomic with their audit record and transactional outbox entry:

- household plus initial owner membership;
- invite consumption plus membership creation;
- membership role/scope change plus authorization-version increment;
- membership revocation plus revocation intent for sessions and offline authorization;
- device/session revocation plus authorization-version increment;
- child archive plus access-state change;
- recovery completion plus factor/session rotation.

The database commit is not reported as success if the mandatory audit/outbox write fails. Delivery from the outbox is retryable and idempotent. Consumers deduplicate by event ID. External revocation propagation may be asynchronous, but new authorization is denied from the committed authorization version immediately.

## Audit contract

Audit events contain: event ID, version, occurred-at, actor type/ID, subject type/ID, resource type/ID, command, outcome, reason code, before/after allowlisted fields, authorization decision, idempotency reference and correlation ID. Secrets, OTP values, invite tokens, raw child data, exact date of birth, photo, voice and free text are forbidden. Retention and access duration remain `[OWNER DECISION REQUIRED]` through the applicable Privacy decisions.

Required event families are `IdentityAccountChanged`, `AuthenticationFactorChanged`, `RecoveryChanged`, `HouseholdChanged`, `MembershipChanged`, `ChildProfileChanged`, `DeviceTrustChanged` and `SessionRevoked`. Event names are requirement-level identifiers, not approval of an API/schema version.

## State-machine rules

- Identity: `UNAUTHENTICATED -> CHALLENGE_PENDING -> AUTHENTICATED`; recovery adds `RECOVERY_PENDING -> RECOVERY_VERIFIED -> RECOVERED` or terminal `RECOVERY_REJECTED`.
- Invite: `PENDING -> ACCEPTED | DECLINED | REVOKED | EXPIRED`; only one terminal transition can win.
- Membership: `INVITED -> ACTIVE -> REVOKED`; role/scope change increments the resource version without bypassing authorization.
- Child profile: `ACTIVE -> ARCHIVED`; released history is not overwritten and archive is not an authentication operation.
- Device: `UNTRUSTED -> TRUST_PENDING -> TRUSTED -> REVOKED`.
- Session: `ACTIVE -> REVOKED | EXPIRED`; a revoked session cannot refresh.

Every transition requires a server-side actor/permission guard. Canonical actors and command permissions are defined in `operations/Actor_Catalogue.csv` and `operations/Identity_Household_Command_Permission_Matrix.csv`. UC-FAM-003 is P0, and `F-*` is the canonical Family App Screen ID namespace.

## Child-data allowlist

Allowed child-profile inputs are an optional nickname, `age_band` and `language_mode`. Exact date of birth, child credential, photo, voice, biometric identifier and unrestricted free text are rejected. Telemetry uses opaque profile IDs and allowlisted operational attributes only. Child data is never used for behavioural advertising. Retention/archive duration remains subject to the applicable open Privacy decisions.

## UI evidence gate

Identity, Household and Device surfaces are Trust Layer screens with `CANONICAL_APPROVED` IDs. Existing prototype/manifest/PNG evidence is catalogued by the gallery and machine validator; missing states stay `NOT_STARTED`. Human visual approval remains a separate gate, and no visual baseline is approved by this document.

## Resolution trace

| Findings | Resolution |
|---|---|
| IH-B01, IH-M04..M07, IH-N04 | FR/Gherkin plus the command, transaction, audit, state and minimization contracts in this baseline. |
| IH-B02 | Status vocabulary above; programme matrices must use it instead of completion-like inventory labels. |
| IH-B03, IH-M01, IH-N01, IH-N02 | Kept blocked and recorded in Owner Decision gaps. |
| IH-M02, IH-N03 | Negative cases are testable; Caregiver limit is four and the recovery copy must not create an upsell path. |
| IH-M03, IH-M08 | State/trace contracts are defined; visual evidence remains honestly blocked. |
| IH-O01, IH-O02 | Retained as governance and negative-test controls. |
