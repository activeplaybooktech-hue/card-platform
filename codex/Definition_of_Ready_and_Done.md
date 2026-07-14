# Definition of Ready / Definition of Done

## Definition of Ready for an implementation task
- Task ID, objective, scope and out-of-scope.
- Actor and business value.
- Approved feature/requirement IDs.
- Data/API/event contracts and state transitions.
- Authorization and privacy constraints.
- Error/fallback paths.
- Acceptance criteria and tests.
- Migration, rollout and rollback requirements.
- Owner and reviewer.
- No unresolved P0 question that changes behavior.

## Definition of Done
- Code reviewed and merged through PR.
- Contracts validated and backward compatibility assessed.
- Unit/integration/contract/E2E tests pass as required.
- RLS/security negative tests pass.
- Telemetry, audit and cost signals added.
- Runbook and operator/UI documentation updated.
- Staging deployment and smoke test pass.
- Rollback/forward-fix rehearsed for high-risk change.
- Requirement traceability updated.
