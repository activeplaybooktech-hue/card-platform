# Offline Content & Licensing — Implementation Package

- Package status: `PLANNING_BASELINE_APPROVED`
- Functional baseline: `OFFLINE-CONTENT-LICENSING-1.0`
- Capability: `CAP-08`
- Feature: `PACK-001`
- Parent use case: `UC-PACK-001`
- Production implementation: `NOT_AUTHORIZED_BY_THIS_PACKAGE`
- Production storage/CDN connection: `PROHIBITED`
- Production signing key creation or custody: `PROHIBITED`
- Requirement mutation: `PROHIBITED`
- Human visual approval: `PENDING`

## Purpose

This package decomposes the approved Offline Content & Licensing implementation plan into contract, data, Core API, worker, Operator Console, Flutter, test, security, observability, release and traceability tasks. It does not implement production code, edit a released contract, create a database migration, connect a provider or select a production cryptographic key.

The package preserves the canonical distinction:

```text
Release Manifest
        !=
Offline Pack Manifest
        !=
Download Job
        !=
Installed Pack
        !=
Offline License
        !=
Effective Entitlement Decision
```

## Source of truth

1. Product Owner Decision Record and `P0_Decision_Status.csv`.
2. `Offline_Content_Licensing_FRS.md`.
3. `Business_Rules.csv` and `State_Transitions.csv`.
4. Cross-module, license, integrity, storage, retry and compatibility models.
5. Contract/API/Event/Error/Data gap matrices.
6. Acceptance features and P0 traceability.
7. `F-026` Screen Requirement, manifest and deterministic evidence.

No implementation task may silently repair or reinterpret a source inconsistency. Every identified gap is routed through a Change Request under `change-requests/`.

## Package contents

- `IMPLEMENTATION_TASK_CATALOGUE.csv`: authoritative list of 30 implementation tasks and their complete trace cards.
- `TRACE_PACK_CATALOGUE.csv`: reusable, resolved mappings for the 12 P0 subflows.
- `DEPENDENCY_GRAPH.md`: delivery dependency graph and gates.
- `CONTRACT_CHANGE_PLAN.md`: additive OpenAPI, JSON Schema, event and error change plan.
- `DATA_MIGRATION_AUTHORIZATION_RLS_PLAN.md`: physicalization order and least-privilege plan.
- `FLUTTER_LOCAL_STORAGE_DOWNLOAD_ARCHITECTURE.md`: device-local persistence, storage and transport architecture.
- `LICENSE_SIGNATURE_INTEGRITY_ARCHITECTURE.md`: entitlement, trusted-time, signing and verification boundaries.
- `SECURITY_TEST_OBSERVABILITY_ROLLBACK_GATES.md`: hard security, test, observability and recovery gates.
- `tasks/`: one implementation brief per catalogue row.
- `change-requests/`: gaps that require explicit authority before downstream implementation.
- `docs/traceability/OFFLINE_CONTENT_LICENSING_IMPLEMENTATION_TRACEABILITY.csv`: task-to-requirement and future-evidence mapping.
- `tests/acceptance/offline_content_licensing/offline_implementation_package.feature`: package-level acceptance criteria.
- `tests/acceptance/offline_content_licensing/validate-offline-implementation-package.cjs`: deterministic package validator.
- `docs/reviews/OFFLINE_CONTENT_LICENSING_IMPLEMENTATION_PACKAGE_REVIEW.md`: independent planning-package review and unresolved gates.

## Common Definition of Ready

`DOR-BASE` means:

1. The functional baseline and referenced Product Owner Decisions are available and unchanged.
2. Every referenced Capability, Feature, Use Case, Business Rule, Screen/State, API, Error, Event, entity transition, Gherkin scenario, visual evidence, security control and NFR resolves to an authoritative source.
3. Applicable Change Requests are accepted by the named owner.
4. Required OpenAPI/JSON Schema/event contracts are versioned and compatibility-reviewed.
5. Synthetic deterministic fixtures, failure vectors and rollback strategy are identified.
6. No P0 product decision is inferred by the implementer.
7. UI tasks have an approved canonical Screen ID; a production golden additionally requires recorded human visual approval.

## Common Definition of Done

`DOD-BASE` means:

1. The task-specific behavior and all referenced positive, alternative, negative, concurrency, crash and security scenarios pass.
2. Backend authorization, RLS defense-in-depth, idempotency, correlation, audit and event/outbox behavior are verified where applicable.
3. No test weakens RLS, signature verification, approval, recall or atomicity gates.
4. Telemetry and logs contain no raw Offline License, signed URL, secret, child PII or unrestricted device fingerprint.
5. NFR measurements are recorded without inventing an SLA/SLO.
6. Rollback, compensation or forward-fix behavior is tested.
7. Traceability is updated from requirement through implementation evidence.
8. No production provider, production key or production data is used.
9. UI evidence remains `PENDING_HUMAN_REVIEW` until an actual human approval record exists.

## Screen and golden rule

Every task contains a Screen and screenshot/golden field. Non-UI tasks use `NOT_APPLICABLE_NON_UI` and point to state, sequence or data-flow evidence. `F-026` tasks reference the existing 60 deterministic BA renders, but those images are not a production Flutter golden baseline. Operator UI tasks remain blocked by `CR-OCL-IMP-006`.

## Approval boundary

Approval of this package authorizes creation of planning artefacts only. It does not authorize changes to `apps/**`, `services/**`, `workers/**`, `supabase/**`, `contracts/openapi/**`, runtime JSON Schemas, infrastructure, package manifests or lockfiles.
