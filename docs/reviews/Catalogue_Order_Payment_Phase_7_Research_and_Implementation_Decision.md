# Catalogue, Order & Payment — Phase 7 Research and Implementation Decision Review

## Outcome

`PRODUCT_BASELINE_SELECTED; GO_FOR_SEPARATELY_AUTHORIZED_PROVIDER_NEUTRAL_CORE; NO_GO_PRODUCTION`

This review supports `docs/decisions/CATALOGUE_ORDER_PAYMENT_PHASE_7_PROVISIONAL_DECISIONS_2026-07-22.md`. Research used current official standards and provider documentation available on `2026-07-22`. Provider commercial claims not evidenced in public technical material remain due-diligence questions rather than assumptions.

## Sources and findings

| Source | Verified fact | Design consequence |
|---|---|---|
| [payOS API](https://payos.vn/docs/api/) | payOS publishes HMAC-SHA256 signing for payment creation, signed payment webhooks and payment-request lookup; payout APIs expose an idempotency key. | payOS can be the first adapter-pilot candidate, but provider verification remains server-side and normalized behind the gateway. |
| [payOS integration overview](https://payos.vn/docs/) | payOS describes return/cancel navigation and a separate merchant webhook. | Platform policy is stricter: return/cancel only drives display/navigation; verified webhook/query/reconciliation is payment proof. |
| [payOS FAQ](https://payos.vn/docs/cau-hoi-thuong-gap/) | Provider documentation says transfers from 22:00–05:00 may be recorded the next morning. | Move the daily D-1 close from 02:30 to 06:30 Asia/Ho_Chi_Minh and retain the seven-day late window. |
| [VNPAY FAQ](https://sandbox.vnpayment.vn/apis/docs/faqs/) | VNPAY explicitly distinguishes frontend Return URL from server IPN. | Confirms the FRS return-URL boundary and makes VNPAY a useful second adapter-conformance candidate. |
| [VNPAY QueryDr](https://sandbox.vnpayment.vn/apis/docs/truy-van-hoan-tien/querydr%26refund.html) | VNPAY publishes signed transaction inquiry with merchant/provider references and GMT+7 timestamps. | Ambiguous payment outcomes can be reconciled through an adapter query without trusting browser navigation. The provider's refund API is not exposed as a product refund flow. |
| [MoMo transaction status query](https://developers.momo.vn/v3/docs/payment/api/payment-api/query/) | MoMo publishes a signed status-query API and requires a minimum 30-second timeout. | Timeout/retry behavior belongs inside the adapter; MoMo is deferred until the core and first adapter are stable. |
| [NIST SP 800-63B](https://pages.nist.gov/800-63-4/sp800-63b.html) | Reauthentication is required to confirm continued subscriber presence; RP policy is authoritative and should react to fraud signals. | Keep purpose-bound recent-auth and immediate risk-event step-up. Numeric 15/5-minute values are a selected platform risk policy, not numbers prescribed by NIST. |
| [OWASP Transaction Authorization](https://cheatsheetseries.owasp.org/cheatsheets/Transaction_Authorization_Cheat_Sheet.html) | Significant transaction data should be visible/bound to authorization; enforcement and transaction data are server-side; authorization credentials are unique and short-lived. | Bind Finance approval to the exact proposal hash/version, enforce it server-side and reject any changed effect. |
| [PCI SSC FAQ 1533](https://www.pcisecuritystandards.org/faqs/1533/) | Sensitive authentication data, including verification codes and PIN/PIN blocks, must not be stored after authorization even if encrypted. | Hosted/provider flow remains mandatory and the platform stores no raw card or sensitive authentication data. |

## Provider comparison

| Criterion | payOS | VNPAY | MoMo | Decision |
|---|---|---|---|---|
| Signed server notification | Publicly documented | IPN/checksum documented | IPN/signature documented | Required adapter conformance |
| Status inquiry | Payment-request lookup documented | QueryDr documented | Signed query documented | Required for UNKNOWN recovery |
| Hosted handoff | Documented | Documented | Documented for supported flows | Client never receives provider secret |
| Public settlement/SLA evidence reviewed | Insufficient for release decision | Insufficient for release decision | Insufficient for release decision | Use authenticated merchant-bank/acquirer settlement as cash truth; contract due diligence remains |
| Repository compatibility | Existing payOS-named baseline path | New adapter | New adapter | payOS first pilot candidate; gateway stays neutral |
| Production selection | Not approved | Not approved | Not approved | No provider selected |

## Decisions

1. Accept OD-COP-018 and OD-COP-020..023 as the provisional Product implementation baseline, with the named release co-signs still pending.
2. Keep OD-010 provider-neutral and designate payOS only as the first sandbox/adapter-pilot candidate.
3. Replace the 02:30 daily close recommendation with 06:30 Asia/Ho_Chi_Minh.
4. Permit planning of COP-I1 and formal contract work under separate authorized tasks; do not implement production in this phase.
5. Keep O-031 `PENDING_HUMAN_REVIEW` and Adjustment provisional.
6. Preserve the no-voluntary-refund product policy; provider correction/refund mechanics, if technically required for a mandatory remedy, remain internal allowlisted commands and never become a consumer refund feature.

## Residual blockers

- Contracted settlement samples/API and source SLA.
- Provider webhook retry/replay/timestamp/key-rotation profile.
- Finance accounting treatment and staffing confirmation.
- Security abuse, authorization and workload-identity review.
- Legal/DPA/commercial and mandatory-remedy review.
- Formal OpenAPI/event/schema and database/RLS design.
- Named-human O-031 approval.
- Separate production task authorization.
