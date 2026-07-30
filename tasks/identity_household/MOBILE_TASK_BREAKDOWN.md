# Mobile Task Breakdown

Target: `apps/family_mobile`. All screens are Trust Layer with canonical `F-*` IDs. OpenAPI 1.2 is additive over retained 1.1; implementation still requires the screen-specific plan gate and human visual approval before accepting goldens.

| Task ID | Scope | Use Case | BR | Screen | API ID | Error ID | Event ID | Gherkin scenario | Definition of Done |
|---|---|---|---|---|---|---|---|---|---|
| TASK-IH-MOB-001 | Adult entry, verification, recovery, settings and step-up client flows | UC-FAM-001 | BR-IAM-001..003 | F-001;F-003;F-004;F-005;F-006;F-051;F-053;F-043 | API-IH-AUTH-001..005; IH-API-031 | AUTH_INVALID_CREDENTIALS;AUTH_RECENT_LOGIN_REQUIRED;AUTH_ACCOUNT_SUSPENDED;RATE_LIMITED;AUTH_OTP_EXPIRED;AUTH_OTP_REPLAYED;STALE_RESOURCE_VERSION | EVT-IH-IDENTITY-001;EVT-IH-RECOVERY-001;AccountPreferencesChanged.v1 | `UC-FAM-001...feature :: An OTP is expired or replayed`; `F-051 separates device notification permission from other preferences`; `Audit persistence fails` | Provider-neutral client; correlation/idempotency propagated; non-enumerating recovery; F-051 account synchronization uses Core API 1.2 while OS notification permission remains local and analytics excluded; accessibility/trust review and human visual approval obtained; Flutter analyze/test pass. |
| TASK-IH-MOB-002 | Household creation, invite/member management and minimal child profile | UC-FAM-002 | BR-IAM-004..008 | F-007;F-008;F-038;F-009;F-037;F-039;F-040;F-010;F-054 | API-IH-HOUSEHOLD-001..003;API-IH-INVITE-001..004;API-IH-MEMBER-001..003;API-IH-CHILD-001..004 | FAMILY_INVITE_EXPIRED;FAMILY_MEMBER_LIMIT;FAMILY_ACCESS_DENIED;CHILD_PROFILE_MINIMUM_DATA;FAMILY_LAST_OWNER_REQUIRED;STALE_RESOURCE_VERSION | EVT-IH-HOUSEHOLD-001;EVT-IH-MEMBERSHIP-001;EVT-IH-CHILD-001 | `UC-FAM-002...feature :: Household creation is delivered twice`; `Accept and revoke race on a one-time invitation`; `Child profile rejects data outside the allowlist`; `Member limit copy does not invent commerce behaviour` | UI never substitutes for backend auth; forbidden child fields absent; member-limit recovery has no commerce path; conflict/retry/offline/session-expired states mapped; required visual/accessibility/trust/ethical-conversion evidence and human approval exist; Flutter tests pass. |
| TASK-IH-MOB-003 | Device/session Security Hub, alerts and shared-device controls | UC-FAM-003 | BR-IAM-001;BR-IAM-003;BR-IAM-006 | F-041;F-042;F-044;F-055 | API-IH-DEVICE-001..004;API-IH-SESSION-001..003;IH-API-027 | AUTH_RECENT_LOGIN_REQUIRED;DEVICE_ALREADY_REVOKED;SESSION_REVOKED;SHARED_DEVICE_MODE_DISABLED;SHARED_DEVICE_MODE_POLICY_DENIED;SHARED_DEVICE_STATE_CONFLICT | EVT-IH-DEVICE-001;EVT-IH-SESSION-001;SecurityAlertChanged.v1;SharedDeviceModeChanged.v1 | `UC-FAM-003...feature :: Revocation races with refresh`; `Current session is revoked`; `An offline device reconnects after revocation` | FAM-003 is approved P0; F-044 production route is in-app only; F-055 uses a strict production adapter/route, 300-second lock, no offline command queue and atomic device-revoke linkage; human visual approval remains pending. |

F-041, F-042, F-043 và F-044 đã có Flutter vertical slice. F-044 production
gateway/route dùng projection `NEW_DEVICE / IN_APP` của contract 1.2; không có
push/email/SMS. F-055 đã có Core API contract/routes, dedicated Flutter
UI/renderer, production adapter/route và 56 PNG candidates. Human visual
approval vẫn là boundary riêng.

F-055 đã resolve `ODG-016` bằng `OD-076`; `IH-API-027`, `IH-DATA-012`,
`IH-EVT-025`, permission và state transition đều phát hành trong 1.2. Core API
đã có read/enable/enter/exit/disable; offline command bị deny. Trusted-device
elevation, durable scheduled timeout reconciliation và signed offline artifact
còn là deployment gate; device-revoke linkage đã atomic.

F-051 có Flutter domain/controller/UI, production Core API gateway/route và 52
candidate PNG. Account preferences được đồng bộ bằng contract 1.2. OS
notification permission vẫn local; OD-043/OD-070 tiếp tục chỉ chặn analytics,
không chặn preference synchronization.

F-009 và F-039 đã có Flutter domain/controller/UI, strict Core API adapters,
production route composition và lần lượt 48/56 candidate PNG. Invite proof
của F-009 chỉ đi qua header; update/revoke của F-039 dùng đúng resource và
authorization version guard. Contract 1.2 cung cấp tên thành viên tối thiểu và
masked invitation recipient. Human visual approval vẫn `PENDING`.

## Visual implementation references

Mọi `TASK-IH-MOB-*` phải đọc Screen Requirement tại `docs/requirements/01_identity_household/screens/<SCREEN_ID>.md`, prototype tại `prototypes/identity-household/index.html?screen=<SCREEN_ID>&state=<STATE_ID>`, token `1.0.0`, logo variant trong manifest và accessibility acceptance mục 18.

F-055 đã có dedicated fixture/renderer và 56 PNG cho 14 state × 4 viewport.
Toàn bộ visual regression baseline của module vẫn chưa được chấp nhận vì human
visual approval là `PENDING`.
