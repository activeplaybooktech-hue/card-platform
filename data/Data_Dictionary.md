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

## Data that is explicitly out of scope for v1
Exact child date of birth, child photo/video/voice, biometric data, diagnosis, school, precise location, free-text child profile, advertising profile.
