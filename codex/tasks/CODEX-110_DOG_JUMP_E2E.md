# CODEX-110 - Vertical Slice CHÓ + NHẢY

## Objective
Demonstrate the full platform using synthetic/mock media first, with no manual database edits.

## User path
Activate pack -> download/verify pack -> scan or choose CHÓ and NHẢY -> Linker resolves FACTUAL -> play approved episode once -> enter SCREEN_HANDOFF -> caregiver records continue/change/stop -> descriptive summary.

## Operator path
Create/approve Card Masters -> Visual Brief -> mock generation candidates -> QA -> human review -> Visual Master -> MotionSpec -> mock episode -> physical proof -> Twin Validation -> release approval/publish -> pack build.

## Required failures
- Invalid activation code.
- Public ID used as activation code.
- Offline and missing asset fallback.
- DOG + FLY routes imagination.
- Agent attempts approve/publish and is denied.
- Bad Twin mapping blocks release.
- Bad release rollback.

## Acceptance criteria
- All states and API calls are contract-compliant.
- No autoplay; handoff is observable and mandatory.
- No camera frame persisted.
- All assets have checksum/provenance.
- Pack signature verified before atomic activation.
- Last-known-good rollback completes within the test target.
- Requirement traceability and screenshots are attached to PR.
