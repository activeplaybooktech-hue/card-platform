# Catalogue, Order & Payment — Phase 8 Expert Assessment

## 1. Decision

| Field | Result |
|---|---|
| Review date | `2026-07-22`; remediation reconciled `2026-07-23` |
| Reviewer capacity | Codex technical/BA assessment; non-signatory |
| Recommendation | `DOCUMENTATION_REMEDIATION_COMPLETE_READY_FOR_EXTERNAL_REVIEW` |
| Phase 8 release gate | `NO_GO_PENDING_EXTERNAL_COSIGNS_HUMAN_VISUAL_AND_PROVIDER_READINESS` |
| Production | `NOT_AUTHORIZED` |
| payOS connected testing | `FAIL_CLOSED_NO_SEPARATE_SANDBOX` |
| O-031 | `SOURCE_REMEDIATED_READY_FOR_HUMAN_REVIEW; HUMAN_APPROVAL_PENDING` |
| Adjustment | `PROVISIONAL_NOT_PROMOTED` |
| COP-I1 | `NO_GO_PENDING_ORDERED_GATES` |

The user authorized Codex to research and make an expert recommendation. That authority does not make Codex a named Finance, Security, Operations, Legal, Safety or Architecture reviewer and does not override the repository rule that visual approval is human-only. This assessment therefore records evidence and a recommendation; it does not fabricate co-signs.

## 2. Executive finding

The provider-neutral domain boundary remains sound. Product documentation remediation is complete, but the release is not approvable yet.

1. payOS officially states that it does not provide a separate sandbox/staging environment. Its suggested integration tests use the production API and real transactions. That conflicts directly with the approved Phase 8 boundary of no production endpoint, no production credential and no live money.
2. O-031 originally lacked selected-record and exact-effect context. The source and deterministic renders now bind the action to one selected record, state the exact zero-money effect and show the next independent-review step. Named-human visual approval is still required.
3. The audit found missing deterministic concurrent first-use behavior, ambiguous `If-Match` applicability, incomplete backfill proof, catalogue status mismatch and unversioned successor fields. The documentation candidate now resolves these findings, including explicit `EVT-COP-037 / ReconciliationMismatchDetected.v2` and `EVT-COP-038 / PaymentCorrectionApplied.v2`; Architecture and the other external reviewers must still approve the candidate as one unit.
4. Six organizational co-signs and named-human O-031 approval remain absent.

The remaining items are external release gates, not documentation defects and not reasons to abandon the module. The correct programme result remains `NO_GO_PENDING_GATES`.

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

Documentation remediation is applied for COP-P8-F01 through F05 in this branch. COP-P8-F06 remains open for any real adapter. The document is now a complete contract candidate for external review, but it is not an approved production contract; the review board must verify it as one unit.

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
- Remediation: `EVT-COP-037 / ReconciliationMismatchDetected.v2` and `EVT-COP-038 / PaymentCorrectionApplied.v2` are explicit documentation successors. The existing event definitions remain unchanged; production dual-publish, consumer migration and retirement require Architecture approval.

### COP-P8-F05 — catalogue status mismatch

- Severity: `P1`.
- Finding: API-COP-037 remains `GAP_PROPOSED` even though the proposal supersedes the opaque resolve command with API-COP-041..045; API-COP-036 is part of the proposal but still has the earlier status.
- Required result: the gap matrix marks 037 do-not-implement/superseded and aligns 036 with proposal status.

### COP-P8-F06 — provider verification profile

- Severity: `P0` for a real adapter.
- Finding: reviewed public payOS documentation does not establish an isolated test environment, webhook retry/replay contract, key-rotation procedure, settlement feed/SLA, DPA or incident obligations.
- Required result: contractual evidence or another separately isolated candidate is required before provider-connected testing.

## 5. O-031 expert pre-review

The Calm Wonder Trust Layer source remediation is complete and the render set is ready for named-human review:

1. `DEFAULT` visibly selects `Đối soát •••• 204` and binds the CTA to its duplicate-notification mismatch and exact zero-money proposal.
2. `CONFIRMATION` restates the reference, mismatch, `0 VND` effect, no accounting entry, unchanged fulfillment/rights and immutable original history before submission.
3. `SUCCESS` shows proposal reference `•••• 842`, the exact unapplied effect and the next independent-review step.
4. `LARGE_TEXT` reflows in deterministic evidence, while keyboard, screen-reader and 200% zoom checks still require a named human.

The expert source disposition is `REMEDIATION_COMPLETE_READY_FOR_HUMAN_REVIEW`. `human_result` remains untouched in the human checklist; no baseline is approved.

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
2. A named human reviews the remediated O-031 renders and records approval, revision or rejection.
3. Architecture reviews the completed documentation candidate and explicit event successor versions.
4. Product/Finance/Security/Legal decide whether to obtain an isolated payOS test arrangement, evaluate a provider with a true sandbox or keep provider-connected work blocked.
5. Only then may the ordered GO/NO-GO for COP-I1 be recorded.
