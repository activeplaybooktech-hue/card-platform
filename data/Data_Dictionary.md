# Data Dictionary - Production Baseline

## Naming and ownership
- Stable business codes are uppercase dotted identifiers, e.g. `ANIMAL.DOG`.
- Database primary keys are UUIDs; stable codes are never reused.
- Versions use semantic versioning where artifacts are externally compatible; aggregate version integers support optimistic concurrency.
- Released versions are append-only.

## Core entities
| Entity | Owner | Purpose | Key invariants |
|---|---|---|---|
| `family.family` | MOD-IAM | Household boundary | Every row has one adult owner |
| `family.child_profile` | MOD-IAM | Minimal dependent profile | No auth account or child media in v1 |
| `knowledge.concept/version` | MOD-KNOW | Stable meaning and approved version | Truth scope/evidence/age required |
| `knowledge.relation` | MOD-KNOW | Linker graph edge | Released runtime uses approved edges only |
| `content.card_master/version` | MOD-CARD | Product content source | Released version immutable |
| `content.visual_master` | MOD-FACTORY | Approved canonical image | Human approval and immutable asset |
| `content.motion_spec` | MOD-FACTORY | Observable movement contract | Start/phases/end/forbidden required |
| `content.dynamic_episode` | MOD-FACTORY | Released dynamic card | `no_autoplay=true`, handoff payload required |
| `physical.physical_edition` | MOD-PHYSICAL | Printable/manufactured card edition | Public identifier separated from activation |
| `physical.twin_manifest` | MOD-TWIN | Digital-physical parity | Validation required before release |
| `commerce.entitlement` | MOD-ENT | Access/ownership | Owned core does not expire with subscription |
| `factory.generation_job` | MOD-FACTORY | Controlled provider work | Hard budget and idempotency required |
| `release.release_manifest` | MOD-RELEASE | Immutable release composition | Approval and publish separated |
| `audit.domain_event_outbox` | MOD-AUDIT | Reliable event dispatch | Same transaction as domain change |

## Identity & Household logical model 1.1

| Entity | Owner | Purpose | Key invariants |
|---|---|---|---|
| `iam.profile` | MOD-IAM | Adult account projection | `account_kind=ADULT`; monotonic `version` and `authorization_version` |
| `iam.authorization_policy` | MOD-IAM/MOD-AUDIT | Versioned command limits and recent-auth TTL | One active policy; values approved in `IH-SEC-1.0.0` |
| `iam.auth_challenge` | MOD-IAM | Purpose-bound Passkey/email-OTP challenge | Digest only; TTL, attempts, one-time consumption |
| `family.family` | MOD-IAM | Household aggregate | Optional display name; exactly one active Owner; one owned Household/account |
| `family.family_member` | MOD-IAM | Adult role in a Household | One Owner, at most one Co-admin, at most four active Caregivers; at most five active Household memberships/account |
| `family.household_invite` | MOD-IAM | Expiring one-time adult invitation | Token and recipient digests only; one terminal transition |
| `family.household_invite_child_scope` | MOD-IAM | Explicit child scope requested by an adult invitation | Same-Household composite foreign keys; no child authentication data; Core API only |
| `family.member_child_scope` | MOD-IAM | Explicit Caregiver-to-child scope | Composite uniqueness; no implicit share-all |
| `family.ownership_transfer` | MOD-IAM | Target-accepted Owner transfer | One pending transfer/Household; source and target differ |
| `family.child_profile` | MOD-IAM | Minimal dependent profile | Nickname optional; age band and language required; deprecated preferences remains empty; no auth account |
| `iam.device_registration` | MOD-IAM | Minimal device trust projection | No precise location/raw integrity token; 3 trusted/account and 10/Household |
| `iam.adult_session` | MOD-IAM | Revocable adult session reference | Digest only; stale authorization version cannot refresh |
| `iam.idempotency_record` | MOD-IAM | Command deduplication | Actor+command+target+key unique; fingerprint conflict fails |
| `iam.break_glass_grant` | MOD-AUDIT | Scoped emergency grant | Independent approver; max 30 minutes; exact command/resource |

The physical foreign-key model is defined by `data/migrations/004_identity_household_v1_1.sql`. The permission boundary is `operations/Identity_Household_Command_Permission_Matrix.csv`; RLS is `data/policies/005_identity_household_rls.sql`. Client business writes are intentionally absent.

## Data that is explicitly out of scope for v1
Exact child date of birth, child photo/video/voice, biometric data, diagnosis, school, precise location, free-text child profile, advertising profile.
