# Scan, Physical Card Recognition & Linker Runtime — Remediation Evidence Re-review

## 1. Review control

- Review date: `2026-07-24`
- Baseline candidate: `SCAN-RECOGNITION-LINKER-1.0`
- Review type: documentation, deterministic acceptance and visual-evidence remediation re-check
- Source review: `docs/reviews/SCAN_RECOGNITION_LINKER_INDEPENDENT_REVIEW.md`
- Status: `READY_FOR_INDEPENDENT_HUMAN_REVIEW`
- Approval authority: `HUMAN/OWNER ONLY`
- Product Owner approval: `NOT_GRANTED`
- Human visual approval: `PENDING`

This document does not overwrite the original independent review. It records the evidence created to address its findings and separates a documentation finding from a future runtime contract/implementation gate. Codex did not close an Owner Decision, sign as a reviewer, approve a visual baseline or approve the FRS.

## 2. Boundary re-check

The remediated baseline preserves this exact sequence:

```text
Physical Card Decode
        ↓
Public Card Resolution
        ↓
Edition / Recall / Compatibility
        ↓
Card Selection Set
        ↓
Linker Resolution
        ↓
Resolution Result
        ↓
Play Session
```

Scan, Card Selection, Linker and Play Session are separate domains. A decoded/recognized Public Card ID identifies a card only; it never grants ownership or entitlement. Activation secrets are outside Scan Play. `SCREEN_HANDOFF`, episode start and playback remain Play Session responsibilities.

## 3. Original finding disposition

| Original finding | Remediation evidence | Documentation disposition | Remaining external gate |
|---|---|---|---|
| `SRL-BLK-001` current resolve API bypasses submitted selection | `API_Contract_Proposal.md`; `API_Event_Gap_Disposition.csv`; immutable selection submission in `State_Transitions.csv` | `REMEDIATED_FOR_FRS_REVIEW` — current `physical_card_ids` request is explicitly legacy/partial and cannot be used as canonical FRS input | Versioned OpenAPI task before runtime |
| `SRL-BLK-002` event provenance incomplete | `Event_Matrix.csv`; `API_Event_Gap_Disposition.csv`; provenance tuple in `Linker_Resolution_Model.md` | `REMEDIATED_FOR_FRS_REVIEW` — current event is explicitly legacy-insufficient and cannot evidence FRS runtime | Versioned event/schema/consumer task before runtime |
| `SRL-BLK-003` safety transport conflict | `Error_Catalogue.csv`; `API_Contract_Proposal.md`; `API_Event_Gap_Disposition.csv` | `REMEDIATED_FOR_FRS_REVIEW` — one transport-neutral, non-overridable domain outcome is canonical; neither 200 nor 403 may create a playable route | API/Safety owners choose the versioned HTTP binding |
| `SRL-BLK-004` visual candidates chose open behavior | F-028/F-029/F-030 Requirements; `prototype.js`; 226 PNG; manifests | `REMEDIATED` — no `Quét thêm thẻ`, positional-role claim or imaginary direct-play action; F-030 confirmation remains not applicable | Human visual review and Owner decisions remain pending |
| `SRL-MAJ-001` recovery dead ends/race | Explicit Scan exits, Selection rollback/conflict and Linker close-without-result transitions | `REMEDIATED` | Human state-owner review |
| `SRL-MAJ-002` recall precedence ambiguous | Canonical precedence in `UC-SCAN-001.02`; guards in `State_Transitions.csv` | `REMEDIATED` — integrity, recall/suspension, retired, compatibility, usable | Human Physical/Safety review |
| `SRL-MAJ-003` visual scenarios compressed | Variant-level F-028/F-030 evidence and exact visual trace | `REMEDIATED` — recall, retired, mismatch, integrity, unavailable, unresolved, safety and offline variants are distinct | Human visual/device review |
| `SRL-MAJ-004` traceability contradicted evidence | Reconciled programme trace, coverage report, 241-row state/variant trace and four manifests | `REMEDIATED` | Human BA/QA review |
| `SRL-MAJ-005` multi-topic evidence hard-coded | Ten synthetic cases across ten topic families plus P0 scenario outline | `REMEDIATED_FOR_FRS_REVIEW` — no single topic controls expected semantics | Golden-set governance/signature remains Owner/Knowledge work |
| `SRL-MAJ-006` F-030 source vocabulary conflict | `Existing_to_Proposed_State_Map.csv`; state-map approval packet | `REMEDIATED_FOR_FRS_REVIEW` — `VALID`/`UNSUPPORTED` are legacy display aliases and cannot collapse truth/access/content axes | Product Owner/UX/API state-map signature |
| `SRL-MIN-001` F-030 plane inconsistent | F-030 Requirement/config/manifest use `CHILD_PLAY` | `REMEDIATED` | Human UX review |
| `SRL-MIN-002` positional role implied | Neutral manual-selection copy; role/order remains versioned and open under OD-023 | `REMEDIATED` | OD-023 signature |
| `SRL-MIN-003` static accessibility cannot close device checks | Accessibility review retains `PENDING_HUMAN_DEVICE` | `ACCEPTED_LIMITATION` | Human/device and future implementation review |

## 4. Machine evidence

| Evidence | Result |
|---|---|
| P0 structural validation | `PASS`: 31 feature files, 130 scenarios/outlines |
| Use Case coverage | `UC-SCAN-001 5/5`; `UC-LINK-001 6/6` |
| Business Rule inventory | 62 IDs; no missing rule reference detected by the P0 validator |
| Multi-topic fixture | 10 cases across 10 topic families; factual, contextual, imaginary, unresolved and safety outcomes |
| Visual manifest validation | `PASS`: 4 manifests, exact 15-state inventory per manifest |
| Visual evidence | 226 real PNG; 241 detailed visual trace rows excluding header |
| Copy/encoding gate | visible/accessibility language gate passed before capture; 151 text files passed UTF-8/LF/mojibake checks |
| Human visual approval | `PENDING`; reviewer unassigned; approved baseline empty |

The P0 validator report is `tests/acceptance/scan_recognition_linker/P0_Validation_Report.md`. The visual trace is `docs/traceability/Scan_Recognition_Linker_Visual_Evidence_Traceability.csv`.

## 5. Current remediation finding count

For documentation and deterministic evidence only:

```text
BLOCKER: 0 unresolved remediation findings
MAJOR: 0 unresolved remediation findings
MINOR: 0 unresolved remediation findings
OBSERVATION: 4
```

This count is a machine/documentation re-check candidate, not the signed independent review required by the approval gate. The original review remains authoritative until named human reviewers accept or reject each disposition.

## 6. Observations retained

### OBSERVATION — Runtime contracts remain intentionally unmodified

OpenAPI, JSON Schema, migration, RLS and production code were not changed. Runtime implementation is fail-closed until the identified versioned contract tasks are approved.

### OBSERVATION — Owner decisions remain open

`OD-020`, `OD-021`, `OD-022` and `OD-023` remain `OPEN` unless a Product Owner signs the prepared provisional/closure packet. Decision-sensitive UI and canonical role semantics remain excluded.

### OBSERVATION — Visual evidence is not a baseline

All PNG files are deterministic review candidates. Accessibility-device review, UX review and human visual approval remain pending.

### OBSERVATION — Golden governance remains separate

The synthetic multi-topic set proves that the FRS test design is not dog-only. It is not released content and does not replace a governed, signed production golden set.

## 7. Re-review conclusion

The remediated documentation is ready for named BA, Privacy, Knowledge, UX, API/Event and Product Owner review. No unresolved documentation BLOCKER or MAJOR was found in this evidence re-check, but the FRS approval lock remains active because Owner signatures, state-map approval, independent human re-review and human visual/device approval are absent.

**Disposition: READY_FOR_INDEPENDENT_HUMAN_REVIEW — NOT APPROVED.**
