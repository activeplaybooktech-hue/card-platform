# Scan, Recognition & Linker — State Mapping Approval Packet

## Control

- Status: `PENDING_OWNER_SIGNATURE`
- Baseline candidate: `SCAN-RECOGNITION-LINKER-1.0`
- Source map: `docs/requirements/05_scan_recognition_linker/Existing_to_Proposed_State_Map.csv`
- Approval authority: `Product Owner`
- Technical preparation date: `2026-07-24`

This packet separates canonical domain states from legacy screen aliases. It does not alter the programme Screen Catalogue and is not approved until the signature record is complete.

## Canonical mapping proposed for approval

| Source term | Canonical treatment | Persistence/event/API rule | UI rule |
|---|---|---|---|
| `RECOGNIZED` | `CARD_CONFIRMED` after mapping, edition, recall and compatibility validation | Candidate recognition alone is not persisted truth | Display calm confirmed feedback only after validation |
| `RECALLED` | `EDITION_RECALLED` | Safety block; cannot be overwritten by retired/incompatible | Calm serious stop/replacement guidance |
| `PARTIAL` | `SELECTION_DRAFT` | Editable CardSelectionSet only | Must not imply Linker result |
| `RESOLVED` in selection catalogue | `SELECTION_SUBMITTED` | Immutable submitted selection only | Must not imply semantic resolution |
| `VALID` in F-030 legacy catalogue | Display alias only | Persist/emit exact `FACTUAL` or `CONTEXTUAL`; never `VALID` | Show the applicable reality wording |
| `UNSUPPORTED` in F-030 legacy catalogue | Display alias only | Persist/emit `UNRESOLVED` semantic outcome or separate `CONTENT_NOT_AVAILABLE` availability; never conflate | Explain whether no released relation or no compatible activity exists |
| `SAFETY_BLOCKED` | `SAFETY_BLOCKED` | Canonical non-overridable outcome independent of HTTP binding | No playable action |
| `VERSION_MISMATCH` | `VERSION_MISMATCH` | No result/episode; close or start a new request with coherent versions | Explain that compatible checked data is required |
| `VALID` in O-008 | Draft validation evidence | Never approval/publish/runtime truth | Explicitly state that validation did not publish |
| `READ_ONLY_RELEASED` | Immutable released relation view | Change creates a new draft lineage | No in-place edit |

## Required Owner decision

Owner approval confirms all of the following:

1. legacy `VALID` and `UNSUPPORTED` remain display aliases only;
2. canonical domain/API/event/storage axes use explicit semantic and availability values;
3. Card Selection completion does not equal Linker resolution;
4. Operator validation does not equal approval/publication;
5. safety and version mismatch remain non-overridable.

## Signature record

```text
Decision: APPROVE | REJECT | APPROVE_WITH_CONDITIONS
Approved by: <named Product Owner>
Authority: <role/mandate reference>
Approval date: <YYYY-MM-DD>
Baseline: SCAN-RECOGNITION-LINKER-1.0
Conditions/expiry/review trigger: <required when conditional or provisional>
Evidence reference: <immutable meeting/minutes/signature reference>
```

Codex/AI Agent cannot fill or activate this record.
