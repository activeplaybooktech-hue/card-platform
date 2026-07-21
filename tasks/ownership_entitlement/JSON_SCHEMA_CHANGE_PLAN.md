# JSON Schema Change Plan

Candidate input: 31 event payload schemas under `contracts/schemas/events/ownership-entitlement/1.2/` and the existing domain-event envelope. This plan creates no new event meaning.

| Task ID | Planned outcome | Gate |
|---|---|---|
| `TASK-OE-SCH-001` | Validate manifest, unique Event ID/name/schema mapping, required envelope composition, version and deterministic payload constraints | All `EV-OE-001..031`; schema validator |
| `TASK-OE-SCH-002` | Field-level privacy and compatibility review | No secret/digest, claimant/ChildProfile history, unrestricted evidence, raw provider/Safety payload or internal risk detail |
| `TASK-OE-SCH-003` | Generate event types, producer/consumer fixtures and compatibility reports | Schema freeze; synthetic fixtures; consumer inventory |

## Schema rules

- Payload IDs are opaque and consumers bind to declared schema version.
- Partition key, aggregate/order version and idempotency outcome are testable where required by `Event_Matrix.csv`.
- State-change payloads contain only allowlisted before/after or state/version facts.
- Transfer payloads exclude ChildProfile, Household activity, play/learning history, device/payment data and prior-grant membership details.
- Offline payloads expose lineage and version references, never signing material.
- Recall payloads carry approved scope/version references, not unrestricted incident evidence.
- Support/dispute payloads never reveal another claimant to requester consumers.
- A schema correction is additive/versioned. Existing committed events are never rewritten.
