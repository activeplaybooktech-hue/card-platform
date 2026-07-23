# Security, Test, Observability and Rollback Gates

- Status: `PLANNING_BASELINE_APPROVED`
- Numeric SLA/SLO: `NOT_APPROVED`
- Production rollout: `NOT_AUTHORIZED`

## Package-local security control catalogue

These aliases do not create new product behavior; each resolves to existing Business Rules and Owner Decisions.

| Control | Requirement |
|---|---|
| `SC-OCL-001` | Backend authorization; Offline module neither creates ownership nor resolves entitlement |
| `SC-OCL-002` | Data minimization; no child PII, raw token, signed URL, secret or unrestricted fingerprint |
| `SC-OCL-003` | Versioned signature, canonicalization, trust-bundle and key lifecycle controls |
| `SC-OCL-004` | Bounded parsing, path sandbox, complete size/checksum and mix-and-match defense |
| `SC-OCL-005` | Crash-consistent atomic active-pointer and activation/rollback receipt |
| `SC-OCL-006` | Monotonic recall/revocation/authorization precedence and stale-state rejection |
| `SC-OCL-007` | Trusted-time/clock rollback resistance |
| `SC-OCL-008` | SoD, dual control, audit, Agent/Support denial and audit-failure fail closed |
| `SC-OCL-009` | Session pin, active/LKG protection and no in-use deletion |
| `SC-OCL-010` | Idempotency, correlation, transactional outbox and bounded replay |
| `SC-OCL-011` | Child-safe projection, no paywall/technical jargon/generative AI/autoplay |
| `SC-OCL-012` | Provider-neutral ports; no direct client/provider call and no production key in code/data/log |

## Test hard gates

1. All 18 feature files and 110 scenarios receive executable step mappings; documentation-only passing is insufficient for implementation DoD.
2. All 70 BR IDs have at least one positive or negative test.
3. All 101 current transitions and every transition accepted through `CR-OCL-IMP-005` have valid and invalid-transition tests.
4. Contract suites cover old/new compatibility, required header behavior and generated TypeScript/Dart parity.
5. Signature suites include canonicalization and negative key/schema/path/file vectors.
6. Mobile fault injection covers app kill, device reboot, network interruption, disk pressure, OS deletion, reference expiry, clock tamper and crash before/after atomic commit.
7. Concurrency suites cover idempotency mismatch, one-active-download, cancel/pause/resume, activation CAS, stale eviction plan, license refresh versus revoke and activation versus recall.
8. RLS suites cover every permitted and denied principal/resource pairing.
9. Privacy suites scan logs, audit payloads, outbox and telemetry for forbidden data.
10. Child-safety suites prove no partial pack, paywall, technical dump, AI/provider call, autoplay or missing `SCREEN_HANDOFF`.
11. Visual suites cover all 15 `F-026` states at `360x800`, `390x844`, `430x932` and `1024x1366`; golden approval remains human-only.
12. NFR tests record distribution and failure cohorts without converting proposed targets into SLA/SLO.

## Observability

Every command and workflow carries correlation and idempotency identity. Observability records allowlisted opaque references, schema/policy/revocation versions, state transition, reason category, retry class, duration/size bucket and outcome.

Forbidden telemetry includes raw Offline License, signed URL/query, child identifier/history, private key, exact device fingerprint, precise location, raw filesystem path and internal risk evidence.

Device outbox replay is bounded and idempotent. Telemetry never drives authorization or local active-pointer state. Retention remains configuration-owned until `OCL-OD-021` is closed.

## NFR measurement gates

- Segment minimum/median/high capability tiers and cold/warm paths.
- Use deterministic small/median/large synthetic packs.
- Record app, schema, pack, platform, network, power and foreground/background cohort.
- Report percentiles and failure distributions, not averages alone.
- Do not hard-code pack count, byte quota, retry budget, chunk size, latency target, battery target or retention duration from this package.

## Rollback and compensation

| Failure | Required outcome |
|---|---|
| Contract rollout incompatibility | Disable new path, retain old compatible reads, forward-fix schema |
| Migration/backfill failure | Leave commands disabled; restore or forward-fix without weakening constraints/RLS |
| Build/validation/signing failure | Keep pack unpublished; create corrected immutable version |
| Download failure | Preserve verified unrelated parts and active pack |
| Integrity failure | Quarantine target; retain active/LKG |
| Activation crash | Resolve from durable pointer/receipt to exactly old or new complete state |
| Update failure | Preserve old active and required LKG |
| Rollback target unsafe/recalled | Refuse target; use approved fallback/handoff |
| Recall/key compromise | Exact-scope contain, supersede/revoke/recall and reconcile; never restore from stale metadata |
| Acknowledgement/outbox failure | Replay idempotently; do not undo committed local safety state |
| No safe local content | Child-safe fallback or `SCREEN_HANDOFF`; technical recovery in Parent/Trust Layer |

Compensation is not a refund/remedy decision. Recall preserves ownership provenance and routes any commercial remedy to the responsible module and Product Owner decision.

## Release gate

Production release requires zero unresolved BLOCKER/MAJOR findings, accepted relevant Change Requests, contract and migration compatibility, Security/Architecture/Mobile/Release/Safety approvals, passed hard tests, reviewed measurements, rollback exercise, complete traceability and actual human visual approval for every production golden.
