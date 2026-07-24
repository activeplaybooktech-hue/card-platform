# Scan, Recognition & Linker — OD-020…OD-023 Signature Packet

## Control

- Status: `PENDING_PRODUCT_OWNER_SIGNATURE`
- Baseline candidate: `SCAN-RECOGNITION-LINKER-1.0`
- Decisions: `OD-020; OD-021; OD-022; OD-023`
- Prepared: `2026-07-24`

The FRS approval gate accepts only `CLOSED` or `PROVISIONAL_SIGNED`. This packet prepares the evidence fields but does not choose an option or change the authoritative Owner Decision Register.

## Current fail-closed treatment

| Decision | Question | Current treatment while unsigned | Production behavior excluded |
|---|---|---|---|
| `OD-020` | Single-card or multi-card camera interaction | F-028 handles one candidate and exits to the selection boundary; manual/hybrid selection remains available | Multi-object camera detection, sequential “scan more” CTA and inferred batch UX |
| `OD-021` | Public metadata cache trust/signing | Online authorized projection or exact verified active offline generation only | Unsigned/stale cache allow, rollback and inferred freshness |
| `OD-022` | Public code standard/profile | Decoder capability abstraction plus manual selection | Treating QR, Data Matrix or another profile as finally approved |
| `OD-023` | Card roles/order semantics | Preserve explicit total display order; no semantic role or positional meaning | Free-text roles, inferred roles, “correct position” copy and scan-arrival semantics |

## Signature block per decision

Each row requires a separate completed block:

```text
Decision ID:
Disposition: CLOSED | PROVISIONAL_SIGNED
Selected option or bounded provisional treatment:
Scope:
Signed by:
Authority:
Signed date:
Effective date:
Expiry/review trigger:
Compatibility/migration note:
Evidence reference:
```

An unsigned packet, meeting placeholder or Codex-generated name is not evidence and does not clear the FRS lock.
