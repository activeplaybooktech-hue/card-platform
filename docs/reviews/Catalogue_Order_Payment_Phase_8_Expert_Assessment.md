# Catalogue, Order & Payment — Phase 8 Expert Assessment

## 1. Decision

| Field | Result |
|---|---|
| Review date | `2026-07-22` |
| Reviewer capacity | Codex technical/BA assessment; non-signatory |
| Recommendation | `REVISE` |
| Phase 8 release gate | `NO_GO_PENDING_HUMAN_GATES_AND_REMEDIATION` |
| Production | `NOT_AUTHORIZED` |
| payOS connected testing | `FAIL_CLOSED_NO_SEPARATE_SANDBOX` |
| O-031 | `EXPERT_PRECHECK_REVISE; HUMAN_APPROVAL_STILL_PENDING` |
| Adjustment | `PROVISIONAL_NOT_PROMOTED` |
| COP-I1 | `NO_GO_PENDING_ORDERED_GATES` |

The user authorized Codex to research and make an expert recommendation. That authority does not make Codex a named Finance, Security, Operations, Legal, Safety or Architecture reviewer and does not override the repository rule that visual approval is human-only. This assessment therefore records evidence and a recommendation; it does not fabricate co-signs.

## 2. Executive finding

The provider-neutral domain boundary remains sound, but Phase 8 is not approvable yet.

1. payOS officially states that it does not provide a separate sandbox/staging environment. Its suggested integration tests use the production API and real transactions. That conflicts directly with the approved Phase 8 boundary of no production endpoint, no production credential and no live money.
2. O-031 does not show the selected record and exact proposed effect in its confirmation render. The generic confirmation cannot demonstrate that the proposer is acknowledging the significant transaction data they intend to submit.
3. The audit found missing deterministic concurrent first-use behavior, ambiguous `If-Match` applicability, incomplete backfill proof and unversioned successor fields on two reused events. This phase records documentation remediation for the first three findings; explicit successor event versions and Architecture review are still required before candidate status.
4. Six organizational co-signs and named-human O-031 approval remain absent.

These are release blockers, not reasons to abandon the module. The correct result is `REVISE`, then repeat the affected gates.

## 3. Official provider evidence

| Source | Verified public fact | Consequence |
|---|---|---|
| [payOS test environment](https://payos.vn/docs/moi-truong-test/) | payOS says it currently has no separate sandbox/staging and that integration trials run through its production API with real transactions. | Provider-connected payOS conformance is prohibited in this phase. Only offline fixtures/fake-adapter tests are allowed. |
| [payOS API](https://payos.vn/docs/api/) | The published payment-request API and webhook endpoint use the production host; webhook payload carries a signature and a `2XX` acknowledges delivery. | Document-level mapping is possible, but it is not sandbox evidence. |
| [payOS signature verification](https://payos.vn/docs/tich-hop-webhook/kiem-tra-du-lieu-voi-signature/) | Payment webhook data uses HMAC-SHA256; the checksum key can be changed in the merchant portal. | Signature fixture tests are possible. A reviewed rotation, overlap, rollback and incident procedure is still required. |
| [payOS webhook](https://payos.vn/docs/du-lieu-tra-ve/webhook/) | The public payload includes payment references, amount, currency, transaction time and a signature. | Exact tuple verification and deduplication can be designed; reviewed pages do not establish a provider delivery nonce, delivery timestamp, replay window or retry schedule. |
| [payOS integration overview](https://payos.vn/docs/) | payOS documents browser return/cancel handling separately from merchant webhook delivery. | Platform policy remains stricter: return URL is navigation/display input only and never payment proof. |
| [VNPAY sandbox payment documentation](https://sandbox.vnpayment.vn/apis/docs/thanh-toan-pay/pay.html) | VNPAY publishes separate sandbox payment and query endpoints and sandbox registration. | VNPAY may be researched later as a non-production conformance alternative; this evidence does not select VNPAY for production. |
| [OWASP Transaction Authorization](https://cheatsheetseries.owasp.org/cheatsheets/Transaction_Authorization_Cheat_Sheet.html) | Significant transaction data should be identifiable and acknowledged; authorization and final execution checks are enforced server-side and bound to the exact operation. | O-031 must show the selected record and exact proposal effect before submit/approval. |
| [NIST SP 800-63B](https://pages.nist.gov/800-63-4/sp800-63b.html) | Reauthentication confirms continued presence; replay resistance relies on freshness such as nonces or timeliness data; the relying party remains authoritative. | The selected 15/5-minute policy remains a Product risk choice and still requires Security co-sign and exact-operation binding. |
| [PCI SSC FAQ 1533](https://www.pcisecuritystandards.org/faqs/1533/) | Sensitive authentication data must not be stored after authorization even if encrypted. | Raw card verification data remains excluded from application storage, fixtures and logs. |

Absence from reviewed public documentation is recorded as `NOT_EVIDENCED`, not as proof that a provider lacks a contractual capability.

## 4. Contract candidate findings

Documentation remediation is applied for COP-P8-F01, F02, F03 and F05 in this branch. COP-P8-F04 and F06 remain open. None of these edits converts the proposal into an approved contract candidate; the review board must verify the complete versioned contract as one unit.

### COP-P8-F01 — concurrent idempotency first use

- Severity: `P0`.
- Finding: the proposal stores an idempotency record but did not state which request executes when two same-key/same-payload commands arrive concurrently.
- Required result: an atomic unique claim allows one executor; same-hash followers observe the stable in-progress resource and never execute; different-hash reuse returns the no-effect conflict.

### COP-P8-F02 — aggregate version applicability

- Severity: `P1`.
- Finding: the common envelope could be read as requiring `If-Match` for creation of a new reconciliation run even though no aggregate version exists yet.
- Required result: `If-Match` is mandatory for mutations of existing record/proposal aggregates and is not supplied for first run creation; run creation is protected by idempotency and bounded-window uniqueness.

### COP-P8-F03 — backfill proof

- Severity: `P1`.
- Finding: the decision package requires bounded range, reason and dry-run counts for a backfill, but API-COP-039 did not make dry-run evidence explicit.
- Required result: a backfill command carries the dry-run result hash/counts and independent approval reference and cannot apply corrections.

### COP-P8-F04 — reused event versioning

- Severity: `P1`.
- Finding: `EVT-COP-029` and `EVT-COP-032` are reused with proposed additive fields but no explicit successor schema name/version.
- Required result: formal candidate review assigns explicit successor versions and compatibility rules; no existing consumer is silently changed.

### COP-P8-F05 — catalogue status mismatch

- Severity: `P1`.
- Finding: API-COP-037 remains `GAP_PROPOSED` even though the proposal supersedes the opaque resolve command with API-COP-041..045; API-COP-036 is part of the proposal but still has the earlier status.
- Required result: the gap matrix marks 037 do-not-implement/superseded and aligns 036 with proposal status.

### COP-P8-F06 — provider verification profile

- Severity: `P0` for a real adapter.
- Finding: reviewed public payOS documentation does not establish an isolated test environment, webhook retry/replay contract, key-rotation procedure, settlement feed/SLA, DPA or incident obligations.
- Required result: contractual evidence or another separately isolated candidate is required before provider-connected testing.

## 5. O-031 expert pre-review

The Calm Wonder Trust Layer, masking, restrained color use, safe offline/error copy and explicit “not applied” language are directionally sound. The render set is not yet ready for human approval because:

1. `DEFAULT` exposes a global “Gửi đề xuất xử lý” action while showing two records and no visible selection. The user cannot tell which record the action targets.
2. `CONFIRMATION` says only “Gửi đề xuất xử lý?” and does not display the record reference, mismatch category, exact effect, money/currency effect, fulfillment/rights effect, accounting treatment or unchanged facts.
3. `SUCCESS` confirms receipt but provides no safe proposal reference, next reviewer/queue status or exact summary of what remains unapplied.
4. `LARGE_TEXT` requires named-human 200% zoom, keyboard and scroll/reflow verification; a screenshot alone cannot close that gate.

The expert recommendation is `REVISE`. `human_result` remains untouched in the human checklist.

## 6. payOS preflight result

The detailed evidence is in `Catalogue_Order_Payment_payOS_Non_Production_Preflight_Scorecard.csv`.

- Documentation/fixture mapping: `PARTIAL_PASS`.
- Provider-connected non-production conformance: `FAIL_CLOSED`.
- Reason: no separate payOS sandbox/staging, non-production credential set or no-money test instruments are publicly offered.
- Allowed now: fake adapter, deterministic provider-neutral comparison fixtures and offline signature examples only under a separately authorized COP-I1 task after ordered gates close.
- Forbidden now: calling `api-merchant.payos.vn`, linking personal/bank accounts, using CCCD, sending any real payment or configuring a live webhook.

## 7. Approval disposition

Codex attests only that this assessment reflects its technical analysis. Codex does not approve the release, contract candidate, provider, O-031 visual baseline or COP-I1 implementation.

Required next decisions:

1. Named Finance, Security, Operations, Legal, Safety and Architecture reviewers co-sign or issue versioned objections.
2. O-031 source is revised to bind the selected record and exact effect, re-rendered, then reviewed by a named human.
3. Architecture reviews the corrected proposal and explicit event successor versions.
4. Product/Finance/Security/Legal decide whether to obtain an isolated payOS test arrangement, evaluate a provider with a true sandbox or keep provider-connected work blocked.
5. Only then may the ordered GO/NO-GO for COP-I1 be recorded.
