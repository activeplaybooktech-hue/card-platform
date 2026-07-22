# Catalogue, Order & Payment — Security and Payment Review

## Status

`REVIEW_COMPLETE_FOR_DOCUMENTATION; IMPLEMENTATION_GATES_OPEN`

## Threat/control matrix

| Threat | Required control | Acceptance evidence | Remaining gate |
|---|---|---|---|
| Client price tampering | Server Quote and immutable Order snapshot | `cart_quote.feature` | Currency/rounding policy |
| Buyer/Household injection | Server-derived PersonAccount and authorized target list | `checkout.feature`; `security_negative.feature` | Guest checkout decision |
| Redirect forgery | Return URL reads server status only | `payment.feature` | Contract implementation |
| Webhook forgery | Adapter signature, timestamp and source validation | `webhook.feature` | Provider selection/signature profile |
| Replay/duplicate delivery | provider_event_id and idempotent processing | `webhook.feature` | Schema/unique constraint task |
| Out-of-order delivery | Version/state guard; no regression | `webhook.feature` | Provider ordering profile |
| Amount/currency/reference mismatch | Exact financial tuple verification | `payment.feature`; `reconciliation.feature` | Currency/provider config |
| Double charge | One payable-balance success; unsafe retry blocked | `payment.feature` | Split/partial policy |
| Timeout/late success | UNKNOWN plus reconciliation; late verified success idempotent | `payment.feature` | Finance/Operations release co-sign and runtime scheduling proof |
| Payment/order partial failure | Durable workflow/outbox and stable replay | `payment.feature`; `order_fulfillment.feature` | Architecture implementation task |
| Duplicate fulfillment/provisioning | Stable request/fact/source IDs | `order_fulfillment.feature` | MOD-ENT contract task |
| Raw card/secret exposure | No PAN/CVV/provider secret; hosted flow; redaction | `payment.feature`; `security_negative.feature` | Provider/PCI assessment |
| Cross-account data access | Resource-scoped, non-enumerating backend guard | `security_negative.feature` | Runtime policy tests |
| Operator abuse | Purpose-bound access, masked projection and independent approval | `security_negative.feature`; `order_problem_mandatory_remedy.feature` | Canonical role propagation; Finance/Security release co-sign; runtime proof |
| Audit bypass | Critical mutation fails closed | `security_negative.feature` | Audit runtime design |

## Mandatory conclusions

- No provider is approved by the existing payOS-named baseline path.
- Raw webhook/provider payload is not normal application-log data.
- Critical payment, ownership and audit facts must not be sampled away.
- Reconciliation is mandatory and never silently overwrites financial history.
- Mandatory remedy/correction is not a consumer refund command.
- Production security review must validate cryptographic algorithms, timestamp tolerance, key rotation, provider source authentication, redaction, retention and incident response after a provider is selected.

## Phase 7 security addendum

The provisional Product baseline separates `FINANCE_OPERATOR`, `FINANCE_APPROVER` and an allowlisted apply workflow; proposer/approver identity must differ, Support and Agent remain denied, and break-glass cannot waive independent approval. Selected recent-auth maxima are 15 minutes for review/proposal and 5 minutes for decision, with immediate step-up after a risk event. Product selection is recorded; Security release co-sign and runtime proof remain pending.

`RECONCILIATION_IDEMPOTENCY_CONFLICT` now specifies a no-effect 409 for same key/different request. Apply verifies exact proposal/source/policy versions and commits correction, audit and outbox atomically or remains unapplied. No provider selection, cryptographic profile or runtime security approval is created by this addendum.
