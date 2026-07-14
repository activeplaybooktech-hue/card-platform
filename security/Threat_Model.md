# Threat model production baseline

## Assets
Child-profile minimal data, family membership, entitlement, activation codes, Card Master, released media, provider credentials, signed pack keys, release approvals, physical production packages, audit logs.

## Trust zones
1. Family device.
2. Public API edge.
3. Core domain services.
4. Operator console/internal API.
5. Temporal/agent sandbox.
6. Media production/storage.
7. Manufacturing partner.
8. Audit/security plane.

## Threats và controls
| Threat | Control |
|---|---|
| Stolen account | MFA for operators, session revocation, risk logging |
| Cross-family data access | RLS + Core API authz + RLS tests |
| Public QR grants ownership | Separate private activation code, hash at rest, rate limit |
| Webhook forgery | HMAC verification, replay window, idempotency, reconciliation |
| Prompt injection from web/source | Treat source as untrusted, tool allowlist, structured output, no direct publish |
| Agent excessive agency | Least privilege, budget cap, timeout, schema-validated business tools |
| Model/asset poisoning | Reference allowlist, checksum, provenance, human review |
| Bad release | Required gates, two-step approve/publish, immutable manifest, rollback |
| Pack tampering | SHA-256 + Ed25519 signature, atomic activation |
| Media leakage | Private candidate buckets, signed URLs, release-only public/CDN paths |
| Printer package tampering | Signed manifest/checksum, approved supplier identity, proof gate |
| Audit deletion | Append-only log, restricted writer, export/retention |
| Camera privacy | On-device decode, no frame persistence by default |
| Child profiling | No diagnostic scores, purpose-limited descriptive telemetry |

## Security gates
- Threat model review before staging.
- Penetration test before public pilot.
- Restore and rollback game day.
- Operator access recertification quarterly.
- Supplier security and confidentiality review before production package transfer.
