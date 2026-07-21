# Ownership & Entitlement — Baseline Manifest

Status: `APPROVED`  
Baseline: `OWNERSHIP-ENTITLEMENT-1.0`  
Approved by: `Product Owner`  
Security reviewer: —  
BA reviewer: —  
Approval date: —  
Production approval: `NOT_GRANTED_RUNTIME_NOT_PRESENT`  
Human visual approval: `PENDING_EXPLICIT_RELEASE_GATE`

## Baseline composition

| Layer | Candidate/version | Included artefacts | Gate state |
|---|---|---|---|
| Requirement | `OWNERSHIP-ENTITLEMENT-1.0` | FRS; `OE-SF-001..010`; 127 Business Rules; 111 transitions; 67 recoverable errors; API/Event/Data/Permission/Security/Merge matrices | `APPROVED` by Product Owner; 25 approved + 9 signed provisional decisions; 0 open P0 |
| Contract | `ownership-entitlement-1.2.0-rc.1` | 30 capabilities mapped to 50 OpenAPI operations; 31 event rows mapped to 31 JSON Schemas | Ready for Architecture/Security/Privacy implementation review |
| Acceptance | `2026-07-21-closure` | Phase 1 and Phase 2 functional, alternative, negative and security Gherkin | Validator must pass before handoff |
| Visual P0 | `Visual Batch A / 2026-07-21` | 8 Screen Requirements; 8 manifests; 120 state classifications; all applicable states rendered at four viewports | Evidence complete; human visual review `PENDING`; no visual baseline approved |
| Traceability | `2026-07-21-closure` | 13 capability/subflow/control rows plus screen/state visual trace | Requirement/contract/acceptance coverage complete; runtime evidence pending |

## Required consumers

- Use `docs/traceability/Ownership_Entitlement_Traceability.csv` for use-case and subflow coverage.
- Use `docs/traceability/Ownership_Entitlement_Use_Case_Alias_Map.csv` when joining legacy Initial Traceability identifiers.
- Treat `PRODUCTION_RUNTIME_NOT_PRESENT`, pending Architecture/Security/Privacy/Legal/Finance review and `PENDING_HUMAN_REVIEW` as release gates, not as completed work.
- Do not infer production readiness from a candidate contract, passing Gherkin syntax, rendered screen or documentation-only validator.

## Explicit exclusions

This baseline does not claim deployed Core API code, database migrations, RLS policies/tests, provider integration, runtime performance, operational staffing or human visual approval. Those items require implementation tasks and human reviewers. It also does not add voluntary/change-of-mind refund behavior.
