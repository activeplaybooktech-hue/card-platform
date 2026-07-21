# CR-OE-IMP-002 — Operator Console screen scope

- Status: `OPEN_REVIEW_REQUIRED`
- Change type: Missing UI requirement/evidence
- Requirement behavior changed by this request: `NONE`
- UI implementation authorized by this request: `NONE`

## Gap

`O-028` is referenced in Ownership & Entitlement/Programme traceability for Support work, but the module has no canonical Operator Functional Screen Requirement, 15-state matrix, route/authorization contract, deterministic prototype, manifest, screenshots or human approval.

## Affected implementation

- Claim-dispute Support triage.
- Support Adjustment proposal and independent review queues.
- Masked Mandatory Remedy/Chargeback and Recall context.
- Operator permission, audit, accessibility and visual tests.

## Required change package

Before source implementation, an authorized requirement task must provide:

1. Canonical Operator Screen ID authority and exact screen boundaries.
2. Actor/permission/resource/purpose scope and proposer/approver separation.
3. Fields allowed for requester, Support, Security and independent reviewer.
4. All 15 state applicability rows and recovery/error mapping.
5. API mapping for `API-OE-005;API-OE-019;API-OE-021..022;API-OE-027..029` as applicable.
6. Trust Layer, accessibility, privacy, child-safety and ethical-conversion review.
7. Deterministic web prototype/component plan, `1440x1024` and `1280x800` evidence, manifest and human visual gate.

## Fail-closed rule

Backend scoped projections and authorization tests may proceed. Operator UI source, routes, Screen/State IDs, prototype, screenshots and goldens remain blocked.

## Reviewers

- Product/Support requirement owner.
- Security and Privacy.
- Support Operations/Safety/Legal where the affected queue requires them.
- Human visual reviewer after the requirement package exists.
