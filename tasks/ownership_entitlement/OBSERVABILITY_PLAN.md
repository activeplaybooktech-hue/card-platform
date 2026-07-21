# Observability Plan

Operational telemetry does not replace immutable audit evidence and must not contain secrets, unrestricted PII or raw child data.

| Task ID | Slice | Required outcome |
|---|---|---|
| `TASK-OE-OBS-001` | Conventions and redaction | Correlation/causation, domain outcome taxonomy, allowlisted attributes and sink-by-sink secret/PII redaction tests |
| `TASK-OE-OBS-002` | Metrics, traces and SLO | Resolver/command latency, error/retry/idempotency/concurrency/outbox metrics, trace continuity and approved SLO dashboards |
| `TASK-OE-OBS-003` | Audit/security monitoring | Privileged reads, cross-scope denials, throttling, signature/replay failures, SoD denials and pseudonymous abuse aggregation |
| `TASK-OE-OBS-004` | Reconciliation and runbooks | Outbox lag/dead letter, projection/version drift, dual-read mismatches, offline key/revoke incidents and rollback/forward-fix runbooks |

## Allowed telemetry

- Opaque resource/category references after authorization.
- Outcome/error category, retry/concurrency category and aggregate/policy/schema version.
- Correlation/causation/idempotency reference.
- Latency, queue lag, consumer version and reconciliation counts.

## Prohibited telemetry

- Activation secret, digest or raw request body.
- Full Public Card ID entered by a user.
- Other claimant identity, Household, contact, device, order or exact claim timestamp.
- Raw ChildProfile scope/history, payment/provider payload or unrestricted dispute evidence.
- Signing key material or internal fraud/Safety incident detail in general product analytics.

## Alert requirements

- Atomic activation rollback/audit/outbox failures.
- Elevated invalid-secret/replay/race patterns without exposing thresholds to clients.
- Resolver source-version conflict or p95 breach.
- Offline signing-key unavailable, invalid-signature or stale-revoke spikes.
- Unauthorized Support/Agent/unknown-service attempts.
- Event lag, dead-letter growth, out-of-order versions and dual-read divergence.
