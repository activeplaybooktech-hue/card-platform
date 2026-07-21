# Security-Control Implementation Plan

| Task ID | Controls | Implementation/evidence objective |
|---|---|---|
| `TASK-OE-SEC-001` | `SEC-OE-001;SEC-OE-002` | Secret-safe activation ingress and server-derived claimant; negative body/query/header substitution and multi-sink redaction evidence |
| `TASK-OE-SEC-002` | `SEC-OE-003..005` | Separate requester, Support and Security dispute projections; purpose/case binding, retention and mutation denial |
| `TASK-OE-SEC-003` | `SEC-OE-006;SEC-OE-007` | Transfer history exclusion and owner-only grant confirmation; schema/privacy and cross-owner negative tests |
| `TASK-OE-SEC-004` | `SEC-OE-008;SEC-OE-012` | Support SoD and Agent deny; self-approval, direct-write, replay/stale-version and break-glass negative tests |
| `TASK-OE-SEC-005` | `SEC-OE-009` | Offline signature, key rotation, expiry, device/source scope and monotonic revoke-version enforcement |
| `TASK-OE-SEC-006` | `SEC-OE-010;SEC-OE-011` | Deterministic resolver and truthful unknown-outcome UI; permutation/property, partial outage and F-020 recovery evidence |

## Security release gates

- Threat model covers credential stuffing, replay, confused deputy, IDOR, enumeration, concurrency, stale authorization, event spoofing, key compromise, insider abuse and privacy leakage.
- Secrets and sensitive evidence are classified at ingress and blocked from logs/APM/analytics/crash/support paths.
- Recent-auth and risk thresholds are server-side policy; remote failures never permanently lock the account.
- Signed provider/Safety facts require issuer authentication, signature verification, replay protection and source/version binding.
- RLS, constraints, signature verification, audit and approval gates cannot be disabled to pass tests.
- SAST, dependency, secret, API authorization and data-flow reviews have no unresolved High/Critical finding.
- Security, Privacy and applicable Legal/Safety reviewer evidence is linked before release.
