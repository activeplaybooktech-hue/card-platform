# Ownership & Entitlement — Documentation Remediation Task Brief (historical input)

## Authority and scope

- Directive date: `2026-07-20`.
- Authority: direct user instruction to research and implement remediation for outstanding independent-review findings.
- Scope status: `AUTHORIZED_DOCUMENTATION_AND_BA_VISUAL_REMEDIATION`.
- Closure status: `SUPERSEDED_BY_2026-07-21_OWNER_IMPLEMENTATION_DIRECTIVE`.
- Production runtime status: `NOT_PRESENT`; this repository contains requirement, contract-candidate, acceptance and visual evidence only.

This brief records the earlier documentation-only boundary. The subsequent Product Owner directive approved the versioned requirement/contract/acceptance/visual closure as baseline `OWNERSHIP-ENTITLEMENT-1.0`. It still does not manufacture a deployed runtime or human-approved visual baseline.

## Approved decision inputs

- `OD-014`: adult `PersonAccount` is the consumer ownership principal.
- `OE-ODG-003`: at most one active HouseholdAccessGrant; no silent auto-grant.
- `OE-ODG-009`: source-specific deterministic merge with exact scoped safety deny.

The closure register now contains 25 approved and 9 Product Owner signed provisional decisions with zero open P0 rows.

## Remediation objectives

1. Replace Household `R-OWNER` as ownership proof with server-derived `ADULT_AUTHENTICATED` PersonAccount and exact resource guards in module BA artefacts.
2. Materialize a deterministic effective-entitlement merge matrix and bind it to the signed lifecycle decisions.
3. Inventory missing API/event/recovery boundaries and document contract compatibility without publishing contracts.
4. Close documentation-only state dead-ends where rollback/release semantics are invariant; keep policy-dependent transitions blocked.
5. Add explicit secret, dispute projection, ChildProfile transfer and separation-of-duties controls.
6. Correct `F-020` unknown network outcome copy and extend approved visual accessibility evidence.
7. Add happy, alternative, negative, concurrency, privacy, authorization and security Gherkin for approved invariants.
8. Reconcile traceability, metadata and independent-review remediation status.

## Visual delivery

- Updated screens: `F-020`, `F-022`, `F-025` metadata/evidence; actor-boundary metadata for the Visual Batch A screens.
- Render source: `prototypes/ownership-entitlement/lib/main.dart`.
- Render method: `FLUTTER_GOLDEN` using deterministic fixtures.
- Viewports: `390×844`, `360×800`, `430×932`, `1024×1366`.
- Human visual approval: remains `PENDING`; Codex does not approve or create a regression baseline.

## Acceptance and stop conditions

- Every changed CSV parses and every reference points to a real artefact or an explicit blocker.
- UTF-8 strict decoding, LF and mojibake scans pass.
- Visual validator and Flutter renderer pass for delivered states.
- No secret, claimant identity, child history or internal operational vocabulary appears on the UI.
- No documentation artefact is represented as deployed production behavior.
- Runtime code, migration/RLS evidence and deployment remain gated by an implementation repository/task, compatibility plan and the normal Architecture/Security/Privacy/Legal/Finance reviews.
