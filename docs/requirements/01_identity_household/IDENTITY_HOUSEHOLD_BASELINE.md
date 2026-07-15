# Identity & Household Requirement Baseline

- Status: `APPROVED`
- Baseline: `IDENTITY-HOUSEHOLD-1.0`
- Approved by: `Product Owner`
- Approval date: `2026-07-15`
- Scope: `UC-FAM-001`, `UC-FAM-002`, `UC-FAM-003`
- Review source: `docs/reviews/Identity_Household_Independent_Review.md`

Approval of this baseline approves the requirement structure, invariants and resolution controls below. It does **not** close `OD-001..006`, `ODG-007`, `ODG-009` or any other row in `docs/decisions/Owner_Decision_Gaps.csv`. Text marked `[OWNER DECISION REQUIRED]` is not production behaviour.

## Status vocabulary

| Status | Meaning |
|---|---|
| `INVENTORIED` | An item has been indexed; no detailed requirement is implied. |
| `REQUIREMENT_DRAFTED` | A testable requirement exists but approval or dependencies remain. |
| `REQUIREMENT_APPROVED_WITH_BLOCKERS` | The requirement baseline is approved; named Owner Decisions still block affected behaviour. |
| `EVIDENCE_COMPLETE` | Required tests and deterministic evidence exist and pass. |
| `HUMAN_APPROVED` | A designated human approved visual evidence. Codex cannot assign this status. |

Counting 15 screen states means only that applicability was inventoried. It is not evidence of reachability, implementation, rendering or approval.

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

Every transition requires a server-side actor/permission guard. Canonical actor vocabulary, command permissions, FAM-003 triage and Screen ID authority remain `[OWNER DECISION REQUIRED]`.

## Child-data allowlist

Allowed child-profile inputs are an optional nickname, `age_band` and `language_mode`. Exact date of birth, child credential, photo, voice, biometric identifier and unrestricted free text are rejected. Telemetry uses opaque profile IDs and allowlisted operational attributes only. Child data is never used for behavioural advertising. Retention/archive duration remains subject to the applicable open Privacy decisions.

## UI evidence gate

Identity, Household and Device surfaces are Trust Layer screens. Screen IDs remain `PROVISIONAL_PENDING_ODG_009`. Prototype source, manifests, PNG renders and human visual approval are `NOT_STARTED` until the related Functional Requirement, actor/permission decisions and state transitions are ready. No visual baseline is approved by this document.

## Resolution trace

| Findings | Resolution |
|---|---|
| IH-B01, IH-M04..M07, IH-N04 | FR/Gherkin plus the command, transaction, audit, state and minimization contracts in this baseline. |
| IH-B02 | Status vocabulary above; programme matrices must use it instead of completion-like inventory labels. |
| IH-B03, IH-M01, IH-N01, IH-N02 | Kept blocked and recorded in Owner Decision gaps. |
| IH-M02, IH-N03 | Negative cases are testable; commerce/limit copy remains blocked by OD-004. |
| IH-M03, IH-M08 | State/trace contracts are defined; visual evidence remains honestly blocked. |
| IH-O01, IH-O02 | Retained as governance and negative-test controls. |

