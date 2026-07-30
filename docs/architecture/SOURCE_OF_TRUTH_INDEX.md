# Source of Truth Index

## Authority order

1. Approved Functional Requirements and task briefs.
2. Approved Business Rules, Owner Decisions and ADRs.
3. Versioned OpenAPI, JSON Schema and event/state contracts.
4. Data Dictionary and security/privacy constraints.
5. Active Playbook Calm Wonder design tokens and supplied brand assets.
6. Runnable implementation source and deterministic fixtures.
7. Rendered evidence from that source.
8. Human-approved visual baseline.

## Core sources

| Concern | Current source | Notes |
|---|---|---|
| Product baseline | `FINAL_End_to_End_Production_Specification.pdf` or `.docx` | Final Pack; ready to build, not launch approval |
| Implementation policy | `AGENTS.md` | Non-negotiable production and UI constraints |
| CODEX-000 scope | Approved attached CODEX-000 task and `codex/tasks/CODEX-000_Repository_Bootstrap.md` | Foundation only |
| Requirement programme | `docs/requirements/00_programme/Requirement_Programme_Plan.md` | Programme governance and traceability |
| Current Identity/Household requirements | `docs/requirements/01_identity_household/**` | Read-only input for this bootstrap |
| Business rules | `operations/Business_Rules_Catalogue.csv` | 114 MUST rules at audit time |
| Roles and permissions | `operations/Role_Catalogue.csv`, `operations/Permission_Matrix.csv`, `operations/Identity_Household_Command_Permission_Matrix.csv` | Backend authorization is canonical |
| Errors | `operations/Error_Catalogue.csv` | Versioned business error vocabulary |
| States | `operations/State_Transition_Matrix.csv`, `contracts/state-transitions/**` | Unlisted transitions are denied |
| Screens | `ux/Screen_Spec_Catalogue.csv`, `ux/Screen_Catalogue_Crosswalk.csv` | F-* and O-* are canonical per ODG-009 |
| OpenAPI | `contracts/openapi/platform-api-1.2.yaml` | Current additive Identity/Household contract; 1.1 and 1.0 remain immutable compatibility baselines |
| JSON Schema | `contracts/schemas/**` | Draft 2020-12 schemas |
| Events | `contracts/Event_Catalogue.csv`, `contracts/schemas/events/**` | Transactional outbox boundaries |
| Data | `data/Data_Dictionary.md`, `data/State_Machines.md` | Released versions are append-only |
| Security | `security/Threat_Model.md`, `security/Data_Classification_and_Retention.md` | Defense-in-depth baseline |
| Testing | `tests/Test_Strategy.md`, `codex/Definition_of_Ready_and_Done.md` | Hard gates may not be waived |
| Owner decisions | `operations/Owner_Decision_Register.csv`, `docs/decisions/Owner_Decision_Gaps.csv` | OPEN decisions are not implementation authority |
| Architecture decisions | `docs/adr/**` | Only explicit statuses carry authority |
| Design standard | `docs/design/ACTIVE_PLAYBOOK_CALM_WONDER_DESIGN_STANDARD.md` | Trust before wonder |
| Screen delivery | `docs/design/SCREEN_DESIGN_DELIVERABLE_CONTRACT.md`, `docs/design/SCREEN_REQUIREMENT_TEMPLATE.md` | 15-state and human-approval gates |
| Tokens | `design/tokens/active-playbook.tokens.json` | Canonical token version `1.1.0` |
| Brand | `design/brand/README.md`, `design/brand/brand-assets.json` | Raster masters are provisional and light-background only |

## Known source gaps

- `codex/AGENTS.md` is referenced by an older README but does not exist; root `AGENTS.md` is current.
- Standalone authoritative Module Contracts and Reference Coverage Set remain open under `ODG-012`.
- `MANIFEST.sha256` belongs to the original baseline commit and is not a manifest of the current repository. It must not be overwritten silently.
- Health/readiness are CODEX-000 technical endpoints and are intentionally outside the approved business OpenAPI.
