# Truth Scope and Reality Mode — Phase 3

- Status: `DRAFT_FOR_OWNER_REVIEW`
- Phase: `PHASE_3_LINKER_CORE`
- Owners: `MOD-KNOW; MOD-LINKER; MOD-SAFETY`
- Production enum changes: `NOT AUTHORIZED`
- Last updated: `2026-07-24`

## 1. Purpose

Phân biệt rõ sự thật đã được phát hành, cách diễn giải theo ngữ cảnh, nội dung tưởng tượng, safety decision và age/mode routing. Tài liệu không tự tạo TruthScope enum hoặc RealityMode enum production.

## 2. Terms that must remain separate

| Term | Meaning | Must not be confused with |
|---|---|---|
| `TruthScope` | Phạm vi mà một released relation được phép khẳng định theo evidence/review | Resolution status, age band, content availability |
| `ResolutionType` | Baseline result: `FACTUAL`, `CONTEXTUAL`, `IMAGINARY`, `UNRESOLVED`, `SAFETY_BLOCKED` | Relation kind, entitlement or error code |
| `RealityMode` | User/session intent governing factual versus imaginative presentation, if approved | `session-plan.mode` learning activity |
| `SessionPlan.mode` | Learning/play route such as `LOOK_IMITATE`, `LINK_COMBINE`, `STORY_ROLEPLAY` | Truth classification |
| `LanguageMode` | Localized approved presentation route | Truth or safety |
| `SafetyDecision` | Blocking/allow decision from released safety rules | “Appropriate for age” or client preference |
| `AgeModeDecision` | Route among already valid/safe approved variants | A mechanism to turn false/unsafe content into valid content |

## 3. Current source conflicts

| Source | Current shape | Conflict/gap |
|---|---|---|
| `BR-LINK-008` | Deterministic by combination, age band, mode and release | Does not identify which mode family |
| `session-plan.schema.json` | Eight learning modes | No reality-mode field |
| `tests/golden/linker_golden_set.csv` | Uses `FACT` as mode | `FACT` is not a session-plan mode |
| `F-030`/`FA-LINK-001` catalogues | Show “reality mode”/factual-imaginary result | No canonical RealityMode contract |
| OpenAPI resolve request | Has age band and language mode | No mode or rule/projection version |
| API gap | `select-mode` on Linker resolution | Confirmation timing and allowed transition are unspecified |

Therefore `RealityMode` remains a logical concept and owner-decision blocker; no production enum is inferred from these sources.

## 4. Truth evaluation

Runtime does not discover new truth. It evaluates the exact normalized combination against an explicit released relation entry whose truth scope and evidence/review provenance already exist.

Required behavior:

1. Reject draft, incompatible or provenance-incomplete relation data.
2. Preserve the relation’s approved truth scope.
3. Never use vector similarity, generative output or client label as truth.
4. Do not widen a contextual or conditional claim into an unconditional factual claim.
5. Do not convert an unresolved combination into factual content through wording.
6. Keep truth classification stable for the same deterministic input tuple.

The exact TruthScope vocabulary and evidence thresholds are governed by Knowledge/Science/Safety approval, not this FRS.

## 5. Safety precedence

Safety is evaluated before age routing and cannot be overridden by the client.

```text
Compatible released input
        ↓
Combination/relation safety evaluation
        ├── blocked → SAFETY_BLOCKED
        └── allowed
                ↓
Truth-scope classification
                ↓
Age/mode/language routing
```

If safety is blocked:

- no episode is selected or started;
- no alternate age band may bypass the block;
- client-supplied “allow”, mode or wording is ignored;
- the result uses an approved safe action/fallback;
- the safety rule/version and decision provenance are audited without exposing restricted incident detail;
- Play Session does not enter Player from this result.

## 6. Age, learning mode and language routing

Age/mode routing happens only after the combination is compatible, safety-allowed and truth-classified.

Routing may select only an approved released variant whose:

- age band and learning mode are eligible;
- language mode is available;
- truth scope is equal to or narrower than the approved relation;
- safety requirements remain satisfied;
- release, rule and content versions are compatible.

An age-appropriate sentence cannot make a false relation factual. A story-oriented learning mode cannot remove the `IMAGINARY` distinction. Missing eligible variants do not authorize runtime generation.

## 7. Imaginary result

`IMAGINARY` is an approved baseline result, not an error and never a “wrong answer”.

Requirements:

- UI and accessibility copy distinguish imagination from real-world factual claims.
- The distinction is conveyed in words, not color alone.
- Content must be released and safety-approved.
- No runtime model generates an episode or explanation.
- Whether the Caregiver must explicitly confirm/select imaginary mode is open.
- A client cannot relabel a factual/contextual/unresolved/safety result as imaginary to bypass rules.

`ODG-LINK-001` must settle canonical RealityMode values, who chooses them, when confirmation occurs and how `select-mode` behaves.

## 8. Contextual result

`CONTEXTUAL` means a released relation is valid only under stated circumstances or needs a missing qualifier/action. The result must:

- preserve the approved condition/qualifier in caregiver-facing language;
- not present a possible relation as universally true;
- never infer the missing context from child data;
- use only approved fallback/prompt content;
- remain deterministic for the exact input tuple.

## 9. Unresolved result

`UNRESOLVED` means no compatible released relation/result exists for the exact input. It does not mean the child answered incorrectly.

- Do not call AI generation.
- Do not synthesize a relation from similarity.
- Return approved caregiver fallback or ask to change cards.
- Keep current ownership/entitlement unchanged.
- Audit safe provenance sufficient to identify the content gap without raw child data.

## 10. Availability and access are separate axes

A relation can be semantically valid while:

- no compatible episode is available;
- effective entitlement is unavailable;
- an offline pack lacks required bytes;
- the selected edition has become recalled.

Those conditions must not rewrite `FACTUAL` into `UNRESOLVED` or `IMAGINARY`. A future contract should carry separate content/access/block reason fields, subject to owner decisions and compatibility review.

## 11. Owner Decisions

- `[OWNER DECISION REQUIRED] OD-023`: role/order grammar.
- `[OWNER DECISION REQUIRED] OD-024`: maximum by age.
- `[OWNER DECISION REQUIRED] OD-025`: deterministic diversity routing seed.
- `[OWNER DECISION REQUIRED] ODG-LINK-001`: RealityMode vocabulary and imaginary confirmation policy.
- `[OWNER DECISION REQUIRED] ODG-LINK-002`: extended semantic types versus relation kinds.
- `[OWNER DECISION REQUIRED] ODG-LINK-003`: entitlement evaluation order relative to semantic resolution.
- `[OWNER DECISION REQUIRED] ODG-LINK-005`: behavior when relation is valid but episode is unavailable.

## 12. Acceptance anchors

- `linker_factual.feature`
- `linker_contextual.feature`
- `linker_imaginary.feature`
- `linker_unresolved.feature`
- `linker_safety.feature`
- `multi_topic_regression.feature`
