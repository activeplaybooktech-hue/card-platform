# CR-OE-IMP-001 — Subscription state terminology consistency

- Status: `OPEN_REVIEW_REQUIRED`
- Change type: Approved-baseline consistency
- Requirement behavior changed by this request: `NONE`
- Implementation authorized by this request: `NONE`

## Gap

The approved FRS states that consumer v1 has no Subscription state `REFUNDED`; verified mandatory correction uses `TERMINATED` plus an append-only `MandatoryRemedyAdjustment` and exact approved effect.

Conflicting derived references remain:

1. `Data_Impact_Matrix.csv` lists `REFUNDED` in the Subscription lifecycle.
2. Two Subscription transition replay descriptions say `Financial source replay returns REFUNDED`.
3. One OwnershipRight transition replay description says `Replay returns REFUNDED`, although the target state is `SUSPENDED`.

## Affected implementation

- Subscription persistence enum/check constraint and generated domain enum.
- State handler idempotency outcomes.
- `SubscriptionStateChanged` producer/consumer tests.
- Migration/backfill mapping and compatibility adapter.
- Mandatory-remedy/chargeback tests and runbooks.

## Requested decision

Requirement owner must approve one consistent resolution:

- align the derived artefacts to the existing FRS/Owner Decision by removing `REFUNDED` as a Subscription/OwnershipRight state and returning the actual committed state plus adjustment reference; or
- issue a versioned requirement/Owner Decision change defining a new state, transitions, error recovery, contract compatibility and compensation semantics.

The implementation package does not select an option.

## Fail-closed rule

Until approved, implementation must not create a `REFUNDED` Subscription or OwnershipRight state, must not generate such an enum and must not infer voluntary-refund behavior.

## Reviewers

- Product/Entitlement requirement owner.
- Commerce and Finance/Legal for mandatory-remedy semantics.
- Architecture and Security for contract/migration impact.
