# OCL-IMP-FLT-10 — F-026 Flutter Screen and Golden Harness

- Status: `BLOCKED_HUMAN_VISUAL_APPROVAL`
- Capability / Feature: `CAP-08 / PACK-001`
- Use Cases: `UC-PACK-001; OCL-SF-001..010`
- Business Rules: all Family/mobile BRs in TP-01..10
- Screen: `F-026`
- States: all 15 canonical states
- APIs: `API-OCL-FAM-001..020`
- Errors: every parent-safe TP-01..10 error projection; raw technical errors prohibited in Child Runtime
- Events: user-visible TP-01..10 events and allowlisted telemetry only
- Entities/transitions: read-only view-model projections of download, installed pack, license, update, rollback and recall state
- Gherkin: `ui/F-026_offline_content_visual.feature @OCL-AC-UI-001..006` plus TP-01..10 UI assertions
- Screenshot/golden: 60 deterministic BA PNGs exist but are `PENDING_HUMAN_REVIEW`; Flutter production golden `NOT_CREATED`
- Security: `SC-OCL-001/002/006/008/009/011/012`
- NFR: `OCL-NFR-003/006..010/013..017`

## Deliverable

Trust Layer Flutter implementation and deterministic widget/golden harness for `360x800`, `390x844`, `430x932` and `1024x1366`.

## Definition of Ready

`DOR-BASE`; named human reviewer has approved the actual `F-026` visual record; API/view-state contracts stable.

## Definition of Done

`DOD-BASE`; all 15 states, semantics, contrast, touch targets, large text, reduced motion and one-primary-action rules pass; golden record contains real human evidence.

## Stop condition

No production golden may be created or replaced by Codex before human visual approval.
