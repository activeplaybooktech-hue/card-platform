# CODEX-020 - Database, Migrations and RLS

## Objective
Apply the approved schema baseline and implement isolation tests.

## Deliverables
- Ordered SQL migrations and forward-fix/rollback notes.
- RLS policies and automated tests for two independent families.
- Append-only released-version tests.
- Outbox dispatcher interface.
- Database data dictionary generated from schema.

## Acceptance criteria
- Family A cannot read or write Family B data through any client-accessible route.
- No client policy exists for factory/release/audit schemas.
- Released Card Master and Dynamic Episode cannot be updated/deleted in place.
- Concurrent activation/order tests are transactionally safe.
