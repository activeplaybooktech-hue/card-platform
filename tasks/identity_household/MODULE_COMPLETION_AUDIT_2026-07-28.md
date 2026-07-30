# Identity/Household Module Completion Audit — 2026-07-28

> Historical snapshot. Superseded for current status by
> `MODULE_COMPLETION_AUDIT_2026-07-29.md`.

## Kết luận

Module đầu tiên **chưa thể đánh dấu hoàn thành production toàn bộ**.

- Released backend boundary cho Identity, Household, invitation, membership,
  ChildProfile và device/session đã được triển khai.
- Tất cả screen thuộc ba mobile task đã có Flutter vertical slice, ngoại trừ
  F-055 bị chặn đúng bởi `ODG-016` và các contract shared-mode chưa phát hành.
- F-009 và F-039 là hai khoảng trống code được phát hiện trong audit này và đã
  được triển khai với Core API adapter, controller, responsive UI, route
  development, localization, tests và golden candidate.
- Production journey vẫn chưa kín vì một số route/projection/provider contract
  chưa được phát hành hoặc chưa có Owner Decision.
- Mọi visual candidate vẫn là `PENDING_HUMAN_REVIEW`; AI không tự phê duyệt hay
  thay thế baseline.

## Ma trận hoàn thành

| Screen | Flutter slice | Core API/runtime boundary | Production reachability | Remaining gate |
|---|---|---|---|---|
| F-001 | Implemented | Bootstrap ports implemented | Active | Human visual approval |
| F-003 | Implemented | Provider-neutral challenge boundary | Active, provider fail closed | Approved production auth provider |
| F-004 | Implemented | Verification gateway plus platform port | Route composed, platform port fail closed | Approved platform credential adapter |
| F-005 | Implemented | Email-code verification gateway | Route composed, provider fail closed | Approved delivery/provider adapter |
| F-006 | Implemented | Recovery request/complete boundary | Route composed, provider fail closed | Approved recovery provider composition |
| F-053 | Implemented | Purpose-bound recent-auth boundary | Development composition complete | Canonical production entry/provider composition |
| F-007 | Implemented | Intentionally no write gateway | Development only | `OD-043` consent choices/receipt |
| F-008 | Implemented | Production Core API adapter | Production route registered by `OD-075` | Identity bearer at runtime; human visual approval |
| F-038 | Implemented | Production invite-create adapter | Development entry only | Canonical F-037 entry and delivery decision |
| F-009 | Implemented in this audit | Production preview/accept/decline adapter | Proof-safe development composition | Canonical proof-safe entry; inviter/Household display names |
| F-037 | Implemented | Member-list adapter | Production read fails closed for incomplete view | Pending-invite and adult display-name projection |
| F-039 | Implemented in this audit | Production member read/update/revoke adapter | Development composition | Canonical production route; adult display name |
| F-040 | Implemented | Production update adapter | Production read fails closed | Authorized ChildProfile summary collection |
| F-010 | Implemented | Production ChildProfile-create adapter | Development entry only | Canonical production route |
| F-054 | Implemented | Production read/update/archive adapters | Development entry only | Canonical route; `OD-036`/`OD-041` restore/retention |
| F-041 | Implemented | Production device-list adapter | Development entry only | Canonical Account/Security entry |
| F-042 | Implemented | Production device/session read/revoke adapters | Development entry only | Canonical Account/Security entry |
| F-043 | Implemented partial product boundary | Released account/permission/add-factor adapter | Development entry only | Factor list/remove/recovery rotation and canonical route |
| F-044 | Implemented development slice | Production unavailable by design | Development only | Alert taxonomy/channel/API/permission/error/event contracts |
| F-055 | Not implemented | No released shared-mode boundary | Blocked | `ODG-016`; API/data/event/permission/state contracts |
| F-051 | Implemented development slice | Production unavailable by design | Development only | Preference persistence/sync/platform permission/analytics contracts |

F-002 và F-052 xuất hiện trong catalogue nhưng không thuộc các mobile task đã
phê duyệt; audit không tự mở rộng hành vi hoặc tạo implementation ngoài task.
Operator UI không được phê duyệt trong baseline 1.1.

## F-009 evidence

- Source: `apps/family_mobile/lib/features/household/invite_response/`.
- Released operations: preview, accept and decline invitation.
- `X-Invite-Proof` is header-only; proof is absent from URL, UI, semantics,
  telemetry and logs.
- POST commands use idempotency/correlation metadata; uncertain retries reuse
  the exact command.
- Strict response allowlists fail closed; terminal invitations are read-only.
- 48 pending golden candidates: 12 applicable states × 4 viewports.

## F-039 evidence

- Source: `apps/family_mobile/lib/features/household/family_member_detail/`.
- Member read is composed from the released list projection; role/scope update
  uses resource version; revoke uses authorization version.
- Owner/non-owner and Co-admin/Caregiver limits fail closed in the client;
  Core API remains authoritative for permission, recent-auth and last-Owner
  protection.
- F-037 → F-039 → F-040 and F-053 resume are composed for development.
- 56 pending golden candidates: 14 applicable states × 4 viewports.

## Verification

- `flutter analyze`: pass, no issues.
- `flutter test --reporter compact`: pass, 658 active tests; 972 golden
  declarations skipped by the default human-review gate.
- `test/app_test.dart`: pass, including F-037 → F-009 with empty query string
  and no proof in URL, plus F-037 → F-039 → F-040.
- F-009/F-039 golden render: 104/104 pass when the explicit review define is
  enabled.
- `pnpm lint`: pass, including Flutter workspace analysis.
- `pnpm typecheck`: pass.
- `pnpm test:unit`: 17/17 package tasks pass; Core API 5 files / 47 tests
  pass.
- `pnpm test:contract`: 1 file / 5 tests pass.
- `pnpm test:integration`: current rerun is environment-blocked because the
  local Docker/Supabase engine is stopped and PostgreSQL
  `127.0.0.1:54322` refuses connections. No database reset or daemon start was
  performed implicitly; prior integration evidence remains recorded in the
  backend status files.
- F-009/F-039 manifests: valid against
  `.agents/skills/active-playbook-screen-design/screen-manifest.schema.json`.
- UTF-8 strict/mojibake scan: pass for 362 changed text files.
- Dependency classification: `FREE_OPEN_SOURCE`; incremental paid cost: `0`.

## Exit gates before production-complete

1. Human visual/accessibility/trust/child-safety/ethical-conversion approval and
   approved baselines.
2. Canonical production routes for development-only screens.
3. Versioned projection additions for names, pending invitations and authorized
   ChildProfile summaries where listed above.
4. Approved provider adapters for authentication/recovery/platform operations.
5. F-044/F-051/F-055 contract and Owner Decision gates.
6. Full end-to-end production-environment test after those gates close.
