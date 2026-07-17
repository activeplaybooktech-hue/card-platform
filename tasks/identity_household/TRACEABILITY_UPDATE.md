# Implementation Package Traceability Update

This is the package-level task trace for baseline 1.1. Authoritative programme and visual matrices reference these task IDs while distinguishing released contract/data artifacts from pending application code.

| Task group | Use Case ID | Business Rule ID | Screen ID | API ID | Error ID | Event ID | Gherkin scenario | Definition of Done / downstream trace update |
|---|---|---|---|---|---|---|---|---|
| TASK-IH-BE-001;API-001;DB-001;EVT-001 | UC-FAM-001 | BR-IAM-001..003 | F-001;F-003;F-004;F-005;F-006;F-053;F-043 | API-IH-AUTH-001..005 | AUTH_INVALID_CREDENTIALS;AUTH_RECENT_LOGIN_REQUIRED;RATE_LIMITED;AUDIT_WRITE_FAILED;AUTH_OTP_EXPIRED;AUTH_OTP_REPLAYED;IDEMPOTENCY_KEY_REUSED | EVT-IH-IDENTITY-001;EVT-IH-FACTOR-001;EVT-IH-RECOVERY-001;EVT-IH-SESSION-001 | All scenarios in `UC-FAM-001_adult_account_lifecycle.feature` | Programme/API/error/event/data/RLS/screen traces released; application implementation and runtime tests pending. |
| TASK-IH-BE-002..004;API-002;DB-002;EVT-002 | UC-FAM-002 | BR-IAM-004..008 | F-007;F-008;F-038;F-009;F-037;F-039;F-040;F-010;F-054 | API-IH-HOUSEHOLD-*;API-IH-INVITE-*;API-IH-MEMBER-*;API-IH-CHILD-* | FAMILY_INVITE_EXPIRED;FAMILY_MEMBER_LIMIT;FAMILY_ACCESS_DENIED;CHILD_PROFILE_MINIMUM_DATA;FAMILY_INVITE_REVOKED;FAMILY_INVITE_ALREADY_USED;STALE_RESOURCE_VERSION;FAMILY_LAST_OWNER_REQUIRED | EVT-IH-HOUSEHOLD-001;EVT-IH-INVITE-001;EVT-IH-MEMBERSHIP-001;EVT-IH-CHILD-001 | All scenarios in `UC-FAM-002_household_care_circle.feature` | Programme/API/error/event/data/RLS/screen traces released; negative/race/privacy runtime tests pending. |
| TASK-IH-BE-005;API-003;DB-003;EVT-003 | UC-FAM-003 | BR-IAM-001;BR-IAM-003;BR-IAM-006 | F-041;F-042;F-044;F-055 | API-IH-DEVICE-*;API-IH-SESSION-* | AUTH_RECENT_LOGIN_REQUIRED;SERVICE_PERMISSION_DENIED;DEVICE_ALREADY_REVOKED;SESSION_ALREADY_REVOKED;SESSION_REVOKED;STALE_RESOURCE_VERSION | EVT-IH-DEVICE-001;EVT-IH-SESSION-001 | All scenarios in `UC-FAM-003_device_session_trust.feature` | FAM-003 is P0 and catalogues are released; revocation/offline/RLS runtime tests pending. |
| TASK-IH-MOB-001..003 | UC-FAM-001..003 | BR-IAM-001..008 | All mobile IDs above | API-IH-* | All mapped UI errors | EVT-IH-* | UI-observable scenarios across all three features | Update Screen Visual Traceability with real source/render/test paths only; human visual approval required; no fake evidence. |
| TASK-IH-OPS-001 | UC-FAM-001;UC-FAM-003;UC-SEC-001 | BR-IAM-003;BR-IAM-006;BR-SEC-003 | NOT_APPLICABLE_IN_1_1 | NOT_IN_1_1 | SERVICE_PERMISSION_DENIED;AUDIT_WRITE_FAILED | EVT-IH-RECOVERY-001;EVT-IH-DEVICE-001;EVT-IH-SESSION-001 | `Support lacks an approved device permission`; `Audit persistence fails` | No operator UI approved in 1.1; a future use case must create a separate UI requirement/evidence task. |

## Required catalogue updates during implementation

- `operations/API_Gap_Matrix.csv`: replace planned API IDs with reviewed OpenAPI operations.
- `operations/Error_Catalogue.csv`: add only approved planned error IDs with HTTP/recovery/audit mapping.
- `contracts/Event_Catalogue.csv`: add reviewed event IDs and payload schema paths.
- `docs/traceability/Initial_Traceability_Matrix.csv`: attach task IDs and actual contract/data/event evidence.
- `docs/traceability/Screen_Visual_Traceability.csv`: replace pending paths only when files exist; retain human approval gate.
- `docs/requirements/00_programme/Requirement_Coverage_Matrix.csv`: never use task creation as evidence of implementation completion.
## Visual documentation evidence

- Screen Requirements: `docs/requirements/01_identity_household/screens/`.
- Prototype: `prototypes/identity-household/index.html` với query `screen` và `state`.
- Manifests: `design/screens/identity-household/<F-ID>/screen-manifest.json` cho ID hợp lệ.
- Gallery: `docs/design/galleries/IDENTITY_HOUSEHOLD_SCREEN_GALLERY.md`.
- Visual review: `docs/reviews/IDENTITY_HOUSEHOLD_VISUAL_REVIEW.md`.
- UI acceptance: `tests/acceptance/identity_household/ui/`.
- PNG evidence: 801 file khớp manifest cho 201 rendered state; các khoảng trống được ghi rõ ở gallery/backlog.
- Human visual approval: `PENDING`.
