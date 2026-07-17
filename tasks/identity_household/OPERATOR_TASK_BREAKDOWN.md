# Operator Task Breakdown

No Operator Console screen was approved in the Identity/Household slice. Canonical support/security permissions exist, but they authorize only the explicit support-case and dual-control break-glass workflows; they do not authorize an operator UI or direct Household/device access.

| Task ID | Scope | Use Case | BR | Screen | API ID | Error ID | Event ID | Gherkin scenario | Definition of Done |
|---|---|---|---|---|---|---|---|---|---|
| TASK-IH-OPS-001 | Future discovery: determine whether a support/security read-only surface is needed; do not implement UI | UC-FAM-001;UC-FAM-003;UC-SEC-001 | BR-IAM-003;BR-IAM-006;BR-SEC-003 | NOT_APPLICABLE_IN_1_1 | NOT_IN_1_1 | SERVICE_PERMISSION_DENIED;AUDIT_WRITE_FAILED | EVT-IH-RECOVERY-001;EVT-IH-DEVICE-001;EVT-IH-SESSION-001 | `UC-FAM-003...feature :: Support lacks an approved device permission`; `UC-FAM-001...feature :: Audit persistence fails` | A future approved use case must define need, least-privilege scope and canonical `O-*` Screen ID; no self-approval/ownership transfer shortcut; Screen Requirement and human visual gate precede implementation. |

Core API must deny support/security device or Household commands unless an exact canonical command permission and scoped workflow grant exists.
## Visual implementation references

Không có Operator Screen trong scope baseline 1.1 nên không yêu cầu prototype/PNG. Nếu một use case tương lai phê duyệt UI, task mới phải bổ sung Screen Requirement, state, prototype, PNG thật, token/logo, accessibility và human approval gate trước implementation.
