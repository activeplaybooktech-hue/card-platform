# Scan, Physical Card Recognition & Linker Runtime — FRS Approval Gate

## 1. Gate control

- Evaluation date: `2026-07-24`
- FRS: `docs/requirements/05_scan_recognition_linker/Scan_Recognition_Linker_FRS.md`
- Baseline candidate: `SCAN-RECOGNITION-LINKER-1.0`
- Current status: `LOCKED_NOT_APPROVED`
- Approval lock: `ACTIVE`
- Approval authority: `Product Owner`
- Independent review: `docs/reviews/SCAN_RECOGNITION_LINKER_INDEPENDENT_REVIEW.md`
- Production implementation authorization: `NOT_GRANTED`
- Remediation re-review: `docs/reviews/SCAN_RECOGNITION_LINKER_REMEDIATION_REVIEW.md`
- Human visual approval: `PENDING`

This gate is fail-closed. A rendered screen, passing structural validator, completed document or AI review is not approval. `APPROVED` is valid only after every gate row is `PASS` and the final metadata contains real human sign-off evidence.

## 2. Current gate matrix

| Gate | Required result | Current result | Evidence and blocking condition |
|---|---|---|---|
| `BLOCKER = 0` | `PASS` | `PENDING_HUMAN_RE_REVIEW` | Remediation evidence re-check finds `0` unresolved documentation blockers; the original signed-independent-equivalent review still records four until named reviewers accept the dispositions. |
| `MAJOR = 0` | `PASS` | `PENDING_HUMAN_RE_REVIEW` | Remediation evidence re-check finds `0` unresolved documentation majors; named BA/domain reviewers have not signed the re-review. |
| `OD-020..023` closed or signed provisional | `PASS` | `FAIL` | All four remain `OPEN`; no signed provisional record with authority/date/scope/expiry evidence exists. |
| `UC-SCAN-001` coverage | `100%` | `PASS` | `Scan_Recognition_Linker_Coverage.csv` and P0 validator report show `5/5` child Use Cases at 100%. |
| `UC-LINK-001` coverage | `100%` | `PASS` | Coverage report and P0 validator show `6/6` child Use Cases at 100%. |
| `BR-SCAN/BR-LINK` ID completeness | `PASS` | `PASS` | Module catalogue has 62 unique rows with no missing ID/requirement: 10 `BR-SCAN-*` and 28 `BR-LINK-*`. End-to-end traceability is evaluated by its separate gate. |
| State mapping Owner-approved | `PASS` | `FAIL` | The legacy-to-canonical map and signature packet are ready; Product Owner/UX/API signatures are absent. |
| API/event gaps identified | `PASS` | `PASS` | `API_Event_Gap_Disposition.csv` identifies and disposes 12 API/event/offline/operator gaps without changing a contract. |
| Offline behavior clear | `PASS` | `PASS` | One verified active immutable generation, exact tuple, recall precedence, mismatch and missing-data fail-closed behavior are explicit. |
| Privacy and recall clear | `PASS` | `PASS` | Camera no-persistence and manual fallback are end-to-end; online precedence is integrity → recall/suspension → retired → compatibility → usable. |
| Gherkin P0 validated | `PASS` | `PASS` | Reproducible validator passes 31 feature files and 130 scenarios/outlines; report is current. |
| Visual evidence P0 complete | `PASS` | `PENDING_HUMAN_VISUAL_APPROVAL` | Four schema-valid manifests and 226 PNG cover every applicable state/variant/viewport; human/device/visual approval remains pending. |
| Multi-topic regression confirmed | `PASS` | `PENDING_KNOWLEDGE_QA_REVIEW` | Ten synthetic cases cover ten topic families and five semantic/safety outcomes; governance/signature is pending. |
| Traceability complete | `PASS` | `PASS` | Programme trace is reconciled; coverage report, four manifests and 241 state/variant evidence rows provide exact paths. |

## 3. Lock semantics

1. Only exact `PASS` satisfies a gate. `PARTIAL`, `NOT_CERTIFIED`, `PENDING` and `BLOCKED` do not.
2. Every PASS must link to current evidence and an accountable reviewer/owner where approval is required.
3. `OD-020..023` provisional treatment is valid only as `PROVISIONAL_SIGNED`, with signatory, authority, date, scope, expiry/review trigger and evidence reference.
4. Closing a documentation gap must not silently change OpenAPI, JSON Schema, migration, RLS or production code.
5. A new BLOCKER/MAJOR, expired provisional decision, changed source baseline or invalidated evidence reopens the lock.
6. Codex/AI Agent may calculate and report gate status but cannot sign, approve or impersonate a reviewer.

## 4. Evidence required to clear the lock

| Evidence ID | Required evidence | Accountable authority |
|---|---|---|
| `SRL-GATE-E01` | Named independent re-review accepting or rejecting remediation dispositions and showing `BLOCKER=0`, `MAJOR=0` | BA plus applicable domain reviewers |
| `SRL-GATE-E02` | Four closed or signed-provisional records for `OD-020..023` | Product Owner and named co-owners |
| `SRL-GATE-E03` | Machine-checkable 100% coverage reports for `UC-SCAN-001` and `UC-LINK-001` | BA/QA reviewer |
| `SRL-GATE-E04` | Unique Business Rule inventory joined to Use Case, state, error, acceptance and trace rows | BA reviewer |
| `SRL-GATE-E05` | Owner-approved state map resolving source conflicts | Product Owner/UX/API owners |
| `SRL-GATE-E06` | Reviewed API/event gap disposition matrix | API/Event/Domain owners |
| `SRL-GATE-E07` | Offline, privacy and recall review with precedence, mismatch, recovery and negative evidence | Privacy/Safety/Offline reviewers |
| `SRL-GATE-E08` | Reproducible P0 Gherkin validator report (`P0_Validation_Report.md`) | QA reviewer |
| `SRL-GATE-E09` | P0 visual packet with all applicable variants, accessibility/device evidence and human visual approval | UX reviewer |
| `SRL-GATE-E10` | Governed synthetic multi-topic regression report | Knowledge/Safety/QA reviewers |
| `SRL-GATE-E11` | Reconciled end-to-end traceability plus visual state/variant evidence index | BA/QA reviewer |

## 5. Current effective metadata

```text
Status: DRAFT_FOR_OWNER_REVIEW
Approval lock: ACTIVE
Baseline candidate: SCAN-RECOGNITION-LINKER-1.0
Approved by: PENDING_PRODUCT_OWNER
BA reviewer: PENDING
Privacy reviewer: PENDING
Knowledge reviewer: PENDING
UX reviewer: PENDING
Approval date: PENDING
```

## 6. Inactive final metadata

The following record must not be copied into effective FRS metadata until every gate row is `PASS`:

```text
Status: APPROVED
Baseline: SCAN-RECOGNITION-LINKER-1.0
Approved by: Product Owner
BA reviewer: <named human reviewer>
Privacy reviewer: <named human reviewer>
Knowledge reviewer: <named human reviewer>
UX reviewer: <named human reviewer>
Approval date: <YYYY-MM-DD>
Approval evidence: <immutable review/sign-off reference>
```

## 7. Current disposition

**FRS APPROVAL LOCK REMAINS ACTIVE.**

Documentation remediation and machine evidence are complete enough for human re-review. The remaining lock conditions are real human/Owner actions: accept the zero-finding remediation disposition, sign `OD-020..023` or an authorized provisional treatment, sign the state map, review multi-topic evidence, complete accessibility/device and human visual review, and fill the approval metadata. The baseline name is reserved as a candidate only. This document does not approve the module, sign on behalf of the Product Owner or close an Owner Decision.
