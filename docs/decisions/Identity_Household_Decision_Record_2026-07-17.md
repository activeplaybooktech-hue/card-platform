# Identity & Household decision record — 2026-07-17

- Status: `APPROVED`
- Approval authority: `Product/Security/UX Owner`
- Approval evidence: direct user directive “đồng ý phê duyệt tất cả” in the implementation task
- Scope: `OD-001..006`, `OD-065..067`, `ODG-007`, `ODG-009`, `ODG-010`, `ODG-013..015`
- Visual approval: not included; all visual candidates remain subject to human visual review

## Approved product baseline

- Passkey is primary and email OTP is the v1 fallback; phone OTP, social login and password are deferred. Provider choice stays behind a Core API adapter/registry.
- Recent authentication is 5 minutes for recovery, factor change, ownership transfer and revoke-all; 15 minutes for role/scope change and revoking another device/session; current-session logout is exempt.
- Each account may own one Household, join up to five Households and trust up to three devices. A Household may contain up to ten trusted devices.
- Each Household has exactly one Owner, at most one Co-admin and at most four active Caregivers. Caregiver limit is not plan-dependent and has no upsell path in v1.
- Ownership transfer requires atomic target acceptance. Lost-account recovery uses a verified support case and two independent approvals; Support cannot transfer ownership directly.

## Approved programme and UX baseline

- UC-FAM-003 is accepted at P0 and is mandatory for the Identity/Household release. The other seven ODG-007 candidates are deferred.
- UC-FAM-001, UC-FAM-002 and UC-FAM-003 remain canonical; lifecycle pieces are subflows/tasks, not new Use Case IDs.
- `F-*` and `O-*` are canonical screen IDs. `FA-*` and `OP-*` remain legacy aliases through the versioned crosswalk. New canonical IDs are `F-053` step-up, `F-054` child edit/archive and `F-055` shared-device mode.

## Approved security baseline

- Canonical actors and command permissions are defined in `operations/Actor_Catalogue.csv` and `operations/Identity_Household_Command_Permission_Matrix.csv`; missing mappings deny.
- Core API is the business boundary. V1 clients have no direct PostgREST access to business schemas. RLS remains enabled as defense-in-depth.
- V1 uses a code-native versioned policy registry. Break-glass requires independent Security and Platform approval, exact scope, a maximum 30-minute lifetime, alerting and audit.
- AI Agent remains denied for every approval, pass, publish and rights-grant transition.

## Deferred decisions outside this record

`OD-016`, `OD-041..043` and `OD-068..070` remain open because the approved baseline did not define a concrete legal-retention, entitlement-grace or observability-vendor answer. They are not used to invent behavior in this Identity/Household release.
