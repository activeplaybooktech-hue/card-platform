# State Machines

## Card Master Version
`DRAFT -> REVIEW_REQUIRED -> APPROVED -> STAGING -> RELEASED -> SUSPENDED/RETIRED`
- No transition to APPROVED without required human review records.
- RELEASED is immutable; revision creates a new version.

## Generation Job
`CREATED -> QUEUED -> SUBMITTED -> GENERATING -> DOWNLOADING -> AUTOMATED_QA -> HUMAN_REVIEW -> APPROVED/REJECTED`
Exceptional: `BUDGET_BLOCKED`, `FAILED`, `CANCELLED`.
- Retry cannot exceed policy.
- A job does not create a released master by itself.

## Dynamic Episode
`DRAFT -> MOTION_SPEC_APPROVED -> GENERATING -> QA_REQUIRED -> HUMAN_REVIEW -> APPROVED -> PACKAGED -> STAGING -> RELEASED -> SUSPENDED/RETIRED`
- `no_autoplay=true` is invariant.

## Physical Edition
`DESIGN -> PREFLIGHTED -> PROOFED -> TESTED -> APPROVED_FOR_PRODUCTION -> IN_PRODUCTION -> RELEASED -> SUSPENDED/RECALLED/RETIRED`
- New digital meaning or safety-critical artwork change creates a new edition.

## Release
`DRAFT -> REVIEW_REQUIRED -> APPROVED -> PUBLISHING -> PUBLISHED -> ROLLED_BACK/SUSPENDED`
- APPROVE and PUBLISH are distinct commands.

## Play Session
`SESSION_CREATED -> CONTEXT_CONFIGURED -> MATERIALS_READY -> CHILD_INVITED -> CARD_SELECTION -> CARD_RECOGNITION -> COMBINATION_RESOLVED -> EPISODE_READY -> EPISODE_PLAYING -> SCREEN_HANDOFF -> REAL_WORLD_PLAY -> OPTIONAL_EXPANSION -> CLOSING -> COMPLETED`
Exceptional: `OFFLINE_FALLBACK`, `RECOGNITION_FALLBACK`, `NO_EPISODE_FALLBACK`, `SAFETY_BLOCKED`, `TECHNICAL_ERROR`, `ABORTED_BY_CAREGIVER`, `CHILD_DISENGAGED`.
There is no `WRONG_ANSWER` or `FAILED_CHILD` state.
# Identity & Household state-transition contract

The canonical machine-readable contract for the first module is `contracts/state-transitions/identity-household-1.0.csv`. It covers adult authentication/recovery, invitation, membership, ownership transfer, child profile, device, adult session and break-glass states. `operations/State_Transition_Matrix.csv` contains the same rows for programme-wide lookup.

Every transition is server-authorized by `operations/Identity_Household_Command_Permission_Matrix.csv`, uses optimistic or terminal-state guards, and writes mandatory audit/outbox evidence in the same business transaction. A transition not listed is denied. Terminal invitation/recovery/session/device outcomes cannot be reopened by a client. Revocation increments a monotonic authorization version before any new refresh or offline grant can be issued.
