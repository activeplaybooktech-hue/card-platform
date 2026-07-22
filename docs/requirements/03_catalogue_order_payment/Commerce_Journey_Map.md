# Catalogue, Order & Payment — Journey and dependency map

## Canonical journey

```mermaid
flowchart LR
    A["Released Product / Offer"] --> B["Cart"]
    B --> C["Server-authoritative Quote"]
    C --> D["Adult Checkout"]
    D --> E["Order with immutable snapshot"]
    E --> F["Payment Intent"]
    F --> G["Payment Attempt 1..n"]
    G --> H["Backend/provider verification"]
    H --> I["Verified Payment"]
    I --> J["Digital Fulfillment Request"]
    I --> K["Physical Fulfillment Request"]
    J --> L["Verified Digital Fulfillment"]
    K --> M["Verified Physical Fulfillment"]
    L --> N["MOD-ENT provisioning"]
    M --> N
```

## Boundary sequence

```mermaid
sequenceDiagram
    participant Adult
    participant Commerce
    participant Provider as Payment adapter/provider
    participant Fulfillment
    participant Entitlement as MOD-ENT
    participant Audit as MOD-AUDIT

    Adult->>Commerce: Select Product/Offer and mutate Cart
    Commerce-->>Adult: Server Quote with version and expiry
    Adult->>Commerce: Confirm checkout and current Quote
    Commerce->>Audit: OrderCreated through durable audit/outbox
    Commerce-->>Adult: Order is pending payment
    Adult->>Commerce: Create PaymentAttempt
    Commerce->>Provider: Provider-neutral adapter handoff
    Provider-->>Adult: Browser/app return (untrusted navigation)
    Adult->>Commerce: Read server payment status
    Provider->>Commerce: Signed webhook or verified status
    Commerce->>Commerce: Verify signature, replay, amount, currency and reference
    Commerce->>Audit: PaymentSucceeded
    Commerce->>Fulfillment: Idempotent digital/physical requests
    Fulfillment-->>Commerce: Authenticated fulfillment facts
    Commerce->>Entitlement: Versioned verified fulfillment source fact/command
    Entitlement->>Entitlement: Apply ownership/entitlement rules
    Entitlement->>Audit: Append resulting rights history
```

The return path never proves payment. Payment never writes rights directly. Fulfillment and rights application may be delayed/retried without duplicating effects.

## Order problem and mandatory remedy

```mermaid
flowchart LR
    A["Adult reports Order problem"] --> B["OrderProblemCase OPEN"]
    B --> C["Support triage"]
    C --> D{"Verified source fact?"}
    D -- "No" --> E["Close without money or rights change"]
    D -- "Yes" --> F["Propose exact Mandatory Remedy / Correction"]
    F --> G["Independent approval"]
    G --> H["Allowlisted workflow applies append-only effect"]
    H --> I["Audit and source-scoped MOD-ENT command if required"]
```

This is not a voluntary refund journey. No public self-service money-return command exists.

## Chargeback

```mermaid
flowchart LR
    A["Verified provider dispute"] --> B["Dispute OPEN"]
    B --> C["Suspend affected source only when required"]
    C --> D["Review / provider evidence"]
    D --> E{"Verified outcome"}
    E -- "Merchant" --> F["Reinstate affected source if suspended"]
    E -- "Customer" --> G["Apply exact independently approved adjustment"]
    F --> H["Close with append-only audit"]
    G --> H
```

## Subscription billing

Subscription billing reuses `PaymentIntent → PaymentAttempt → Verified Payment`. A verified renewal updates only the subscription source. Failure may enter retry/past-due/grace according to approved policy. Expiry never removes independently owned core.

## Trust and safety checkpoints

| Checkpoint | Required evidence | Fail-safe result |
|---|---|---|
| Catalogue publication | Approved version, disclosure completeness and effective window | Product/Offer is not purchasable |
| Quote | Server calculation, version, expiry and exact input versions | Checkout cannot consume stale amount |
| Order | Adult/server identity, Quote version, terms snapshot and idempotency | No duplicate or client-priced Order |
| Payment | Signature/source, replay, exact financial tuple and current state | No paid state or fulfillment |
| Fulfillment | Verified payment source, immutable OrderLines and idempotency | No request or downstream provisioning |
| Ownership/Entitlement | Verified fulfillment and MOD-ENT rules | No direct Commerce grant |
| Mandatory remedy | Verified legal/commercial source and independent approval | Case remains inert/unapplied |
| Chargeback | Verified provider dispute and source-scoped outcome | No broad deletion or unrelated revocation |

## No-commerce child boundary

Child Play cannot enter this journey. A child-facing surface must not render Product, price, premium status, paywall, purchase CTA, renewal or marketing. Any transition from Play Mode to commerce must stop at a parent gate outside Child Play and require an authenticated adult.
