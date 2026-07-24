# Role and Order Grammar Proposal — Decision Frame

- Status: `BLOCKED_OWNER_DECISION`
- Decision: `OD-023`
- Related dependency: `OD-024`
- Implementation: `NOT AUTHORIZED`

## 1. Decision boundary

Phase 2 requires a grammar profile but does not choose the grammar. The Product Owner must decide whether meaning comes from:

- unordered membership only;
- explicit list order;
- named semantic roles;
- a combination of order and named roles;
- mode/profile-specific variants.

No option is recommended or marked approved by this document.

`operations/Owner_Decision_Register.csv` attaches OD-023 to `UC-LINK-001`, but the decision necessarily constrains the upstream CardSelectionSet contract and F-028/F-029 interaction. Scan may preserve order and provenance; it may not decide Linker semantics.

## 2. Invariants independent of the decision

1. Card identity, UI position, scan arrival order and semantic role are separate fields.
2. The submitted selection list has deterministic order.
3. Reorder and role assignment are explicit versioned changes.
4. Unknown, missing, duplicate or disallowed role assignment fails validation when a profile requires roles.
5. Client cannot invent role names.
6. Grammar/version is included in submission and downstream provenance.
7. Same submitted set/order/role/profile version yields the same normalized input.
8. Roles never grant Household authorization, ownership or entitlement.

## 3. Decision matrix for OD-023

| Option | Domain shape | UI impact | Compatibility impact | Risk to review |
|---|---|---|---|---|
| Membership only | Unique selection set, order preserved only for display | No role assignment | Simplest; cannot express directional relations | May lose intended semantics |
| Order carries meaning | Ordered list + grammar profile | Reorder interaction and explanation required | Existing string arrays need explicit order contract | Accidental reorder changes meaning |
| Named roles | SelectionRole per item + role grammar | Role assignment/validation UI required | New enums/profile/version and migrations later | Vocabulary complexity and localization |
| Order + named roles | Both order and role constraints | Highest interaction load | Largest contract/version surface | Duplicate sources of meaning |
| Mode/profile specific | Grammar selected by released profile | Conditional UI and fallback rules | Strong version/provenance requirements | Complexity and stale profile mismatch |

## 4. Questions requiring Product Owner answer

1. Does order have semantic meaning or only presentation meaning?
2. Are roles required for every multi-card selection or only some relation profiles?
3. Who assigns roles: Caregiver, released rule profile, or deterministic normalization?
4. Can the same card occupy more than one role? The current duplicate invariant says one active PhysicalCardID, so an exception would require a separate decision.
5. What happens when a card cannot satisfy a required role?
6. How is role grammar explained in age-appropriate caregiver copy?
7. Can a submitted selection be reordered without creating a new selection version?
8. What is the compatibility behavior for clients that know only ordered IDs?

## 5. Safe Phase 2 baseline

Until OD-023 is approved:

- preserve deterministic order;
- allow add/remove/reorder at the logical model level;
- keep `selection_role` absent;
- do not expose production role labels or role assignment controls;
- do not submit to a role-requiring Linker profile;
- report `SELECTION_GRAMMAR_UNDECIDED` as a requirement blocker, not a production error code;
- keep prototypes/render blocked for role/order-specific states.

## 6. Acceptance expectations after decision

The selected option must add:

- versioned grammar profile;
- field-level contract and compatibility analysis;
- positive, invalid, missing, duplicate, stale-profile and reorder tests;
- user-facing copy and accessibility semantics;
- migration/rollout behavior if existing SessionPlan arrays remain supported;
- deterministic Linker normalization provenance.
