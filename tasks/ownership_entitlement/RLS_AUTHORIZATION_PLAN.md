# RLS and Authorization Plan

Core API performs business authorization. RLS remains enabled as defense in depth and does not authorize direct client mutation of ownership or entitlement facts.

| Task ID | Boundary | Planned enforcement |
|---|---|---|
| `TASK-OE-AUTHZ-001` | Ownership/source reads | Adult sees own safe OwnershipRight/source projection; cross-account and anonymous access denied without existence disclosure |
| `TASK-OE-AUTHZ-002` | Household grant/effective access | Active membership and ChildProfile scope are required for use; only owner PersonAccount confirms grant mutations; Co-admin proposal is inert |
| `TASK-OE-AUTHZ-003` | Activation/credential | Client roles cannot read credential rows/digest; allowlisted service only; claimant derived from server context; recent auth enforced |
| `TASK-OE-AUTHZ-004` | Claim dispute | Requester sees own opaque case; Support assignment/purpose scope; Security incident scope; all sensitive reads audited |
| `TASK-OE-AUTHZ-005` | Subscription/Gift/Transfer/Offline | Participant/resource/device/version scopes; ChildProfile cannot claim/accept/own; stale/revoked versions fail closed |
| `TASK-OE-AUTHZ-006` | Remedy/Recall/Support/Agent | Trusted service facts only; author/approver/apply separation; Agent/unknown/break-glass mutation denied |

## RLS policy requirements

- Separate safe read projections from internal aggregate/secret/evidence rows.
- No authenticated client `INSERT/UPDATE/DELETE` policy for business-critical ownership, grant, credential, adjustment, recall or license records.
- Service roles are capability- and resource-scoped; a service credential does not bypass domain guards.
- Revoked membership/session/device/authorization version is denied immediately at the online boundary.
- Support and Security cannot enumerate unrelated cases or ownership.
- Audit/outbox tables are append-only to application actors and never readable as unrestricted user projections.

## Required RLS/authorization tests

- Own-resource positive cases.
- Anonymous, other-adult, cross-Household and forged-ID denial.
- Revoked member/caregiver, stale ChildProfile scope and stale device/revoke-version denial.
- Co-admin direct mutation and owner-substitution denial.
- Requester/Support/Security cross-case denial and sensitive-read audit evidence.
- Agent, unknown service, self-approver and break-glass ownership mutation denial.
- RLS remains enabled throughout test execution; tests cannot use disabling RLS as setup.
