# CR-OE-IMP-003 — Phase-2 Family UI scope

- Status: `OPEN_REVIEW_REQUIRED`
- Change type: Deferred UI requirement/evidence
- Requirement behavior changed by this request: `NONE`
- Flutter screen implementation authorized by this request: `NONE`

## Gap

The approved FRS and traceability define Phase-2 domain behavior for Subscription, Gift, Transfer, Offline License, Mandatory Remedy/Chargeback, Recall and Support Adjustment, but their Family UI scope is explicitly deferred. No canonical complete screen/state/evidence package exists for these lifecycles.

## Affected implementation

- Subscription management and expiry/grace/downgrade messaging.
- Gift prepare/revoke/claim status.
- Transfer request/accept/cooling-off/conflict status.
- Offline-license management, refresh/revoke/expiry and device-cap messaging.
- Order-problem/mandatory-remedy/chargeback appeal status.
- Recall/replacement/safe-subset messaging.
- Family-facing Support Adjustment/case status.

## Required change package

- Product-approved screen inventory and canonical IDs.
- Journey allocation between Family App, web Commerce and Support; no commerce in Child Play.
- All 15 states, API/error/event mapping and safe recovery.
- Consumer terms/copy reviewed by Legal/Finance/Safety/Privacy as applicable.
- Active Playbook Trust Layer, deterministic fixture/component/render plan, accessibility and human visual gate.
- Trace chain through exact Gherkin and implementation task IDs.

## Fail-closed rule

Backend, contract, migration and non-visual offline verification tasks may proceed. Flutter may implement only approved P0 screens and their existing states; it must not invent Phase-2 routes or copy.

## Reviewers

- Product Owner and relevant domain owners.
- Legal/Finance for Commerce/remedy copy.
- Safety for Recall copy.
- Security/Privacy and human visual reviewer.
