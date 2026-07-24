# Scan and Linker API Contract Proposal — Phase 1–5 Gap Inventory and FRS Disposition

- Status: `PROPOSAL_ONLY`
- OpenAPI change: `NOT AUTHORIZED`
- Schema change: `NOT AUTHORIZED`

## 1. Purpose

Ghi rõ contract gap cần một task versioned riêng. Tài liệu này không tạo route, OpenAPI operation hoặc JSON Schema.

## 2. Public Card Resolution

Proposed operation:

`GET /v1/public-cards/{publicId}`

Minimum request context:

- normalized public identifier in the path or an approved privacy-preserving alternative;
- correlation ID;
- authenticated/authorized runtime context if metadata is not fully public;
- optional current mapping/release version for conditional response.

Minimum safe response:

- opaque `physical_card_id`;
- `card_master_version_id`;
- `physical_edition_id`;
- `mapping_version`;
- minimal localized display projection;
- no ownership, entitlement, activation secret, claimant or Household data.

Required errors:

- invalid/malformed identifier;
- not recognized;
- ambiguous mapping;
- mapping version/integrity unavailable;
- rate limited;
- service permission denied.

Blocked by:

- `[OWNER DECISION REQUIRED] OD-021` cache signature profile;
- `[OWNER DECISION REQUIRED] OD-022` code standard/profile.

## 3. Physical Edition Status

Proposed operation:

`GET /v1/physical-editions/{editionId}/status`

Minimum safe response:

- opaque edition ID and version;
- lifecycle status;
- recall/suspension applicability and safe action category;
- compatibility bounds/result input version;
- projection version and evaluated/published time;
- no manufacturing secret or claimant data.

Required behavior:

- `RECALLED` and applicable `SUSPENDED` fail closed;
- `RETIRED` is distinct from recall;
- stale/unknown status cannot be treated as released;
- conditional/cached response must not mask a newer recall.

## 4. Card Selection Mutation

Proposed operation:

`POST /v1/sessions/{id}/card-selections`

The path is inherited from the programme API gap and does not assign aggregate ownership. A contract task must decide whether the aggregate belongs to Session or a separate selection resource.

Minimum command:

- selection intent (`CREATE`, `ADD`, `REMOVE`, `REORDER`, future approved `ASSIGN_ROLES`, `SUBMIT`);
- PhysicalCardID/edition reference or validated public mapping reference;
- immutable item source (`CAMERA`, `MANUAL`, `DIGITAL_LIBRARY`);
- complete ordered selection-ID list for reorder;
- approved role assignment and grammar profile/version only after OD-023;
- constraint profile/version and expected CardSelectionSet/Session versions for submit;
- `Idempotency-Key`;
- `X-Correlation-ID`.

Minimum response:

- opaque selection-set ID;
- monotonic version and draft/submission status;
- ordered safe selection projection;
- item source and derived aggregate source category;
- validation/constraint/grammar provenance/version;
- idempotent submission reference and authorized Session state when submit commits;
- no entitlement claim.

Required errors:

- invalid/stale selection;
- edition recalled/retired/incompatible;
- duplicate ignored or idempotent current outcome;
- version conflict with current safe projection;
- below-minimum, above-approved-maximum, invalid order/role/profile;
- selection submission/Session state conflict;
- authorization denied;
- audit write failure where audit is mandatory.

Submission requirements:

- minimum one selection is inherited from the programme transition;
- maximum value cannot be defined until `OD-024`;
- role/order semantics cannot be defined until `OD-023`;
- lock exact immutable selection version;
- transition `CARD_SELECTION → CARD_RECOGNITION`, audit/outbox and idempotency outcome atomically;
- generic client-appended Session events cannot bypass aggregate authorization/validation.

## 5. Session selection event gap

Proposed domain/session event:

`CardSelectionSubmitted`

Required payload families:

- event/schema versions and per-Session ordering identity;
- Session, selection-set, submission and submitted-version references;
- ordered safe selections with item/aggregate source provenance;
- approved role/grammar and constraint profile versions when applicable;
- mapping/edition/compatibility versions;
- previous/next Session states;
- idempotency, correlation and audit provenance.

Current `session-event.schema.json` has `CARD_RECOGNIZED` but no selection changed/submitted event and an unconstrained payload. It must not be overloaded without a versioned compatibility decision.

## 6. Compatibility analysis

| Current source | Gap |
|---|---|
| OpenAPI 1.0 `POST /v1/card-combinations/resolve` | Bypasses explicit public-card/edition/selection resource boundaries and accepts physical IDs directly |
| `physical-card.schema.json` | Allows only `QR` and `DATA_MATRIX`, while `OD-022` is still open |
| `session-plan.schema.json` | Contains `physical_cards` as strings, without selection source/version/provenance |
| `session-event.schema.json` | `CARD_RECOGNIZED` cannot prove exact selection submission/version/order/roles/constraints |
| OpenAPI resolve request | `maxItems=6` conflicts with open OD-024 and cannot be treated as approved maximum |
| Error Catalogue | Has core recognition/edition errors but no released selection count/order/role/submission errors |

### 6.1. FRS boundary disposition

The current OpenAPI shape is a legacy/partial contract input and is **not** the canonical FRS command boundary. For this FRS:

1. only an immutable, successfully submitted `CardSelectionSet` may become Linker input;
2. a client-supplied `physical_card_ids` array is never proof of mapping, edition validation, selection submission, order/role semantics, ownership or entitlement;
3. an implementation using the current request shape must remain blocked until a separately authorized versioned contract preserves the submitted-selection identity/version and complete evaluation context;
4. approving the FRS approves this boundary rule and gap disposition, not the existing OpenAPI request shape.

This removes ambiguity in the documentation baseline without modifying or silently superseding OpenAPI.
| Event Catalogue | No published CardSelectionUpdated/CardSelectionSubmitted contract |

No compatibility issue may be “fixed” by editing these contracts in this BA task.

## 7. Existing Linker resolution POST

Current operation:

`POST /v1/card-combinations/resolve`

Current useful baseline:

- idempotency and correlation headers;
- physical card IDs, age band, language mode and optional offline release ID;
- baseline result type, nullable episode, caregiver prompt and fallback type.

Phase 3 gaps:

- request accepts physical IDs directly instead of exact submitted CardSelectionSet/submission/version;
- no deterministic order/role/grammar/constraint provenance;
- no learning mode or canonical RealityMode;
- no relation projection, Linker rule, safety, routing or content manifest version;
- no resolution ID/version or deterministic input fingerprint;
- response conflates semantic result, content availability and access;
- no complete audit/provenance context;
- request `maxItems=6` conflicts with OD-024;
- Safety is both a 200 enum outcome and a 403 Error Catalogue entry.

A future versioned contract must not accept client truth/safety/episode/entitlement authority.

## 8. Read Linker Resolution

Proposed operation:

`GET /v1/linker/resolutions/{id}`

Minimum request:

- opaque resolution ID;
- authenticated adult context and exact Session/Household/child scope;
- correlation ID;
- optional known result version for conditional read.

Minimum requester-safe response:

- resolution ID/version and Session state;
- safe selected-card display projection;
- baseline semantic result type;
- user-safe safety/routing/content/access outcome;
- approved episode/fallback availability;
- non-sensitive release/projection/rule provenance summary;
- no restricted safety detail, raw child data, audit internals or ownership claim.

Cross-Household, unknown and unauthorized reads must use requester-safe non-enumerating behavior.

## 9. Select or confirm RealityMode

Programme gap:

`POST /v1/linker/resolutions/{id}/select-mode`

This operation is blocked by `[OWNER DECISION REQUIRED] ODG-LINK-001`.

Before a contract can be proposed as implementable, Owner must decide:

- canonical RealityMode values;
- whether classification is automatic, selected before resolution or confirmed after an imaginary result;
- who may choose and whether a durable domain transition occurs;
- how mode interacts with age, learning mode, language and offline data;
- whether `ImaginaryModeSelected` is a domain event or telemetry only.

Any future command needs expected result/Session version, idempotency/correlation and a backend rule that mode cannot override truth or `SAFETY_BLOCKED`.

## 10. Read Linker rule compatibility

Proposed operation:

`GET /v1/linker/rules/version`

Minimum response:

- active release ID;
- RelationProjection and LinkerRuleSet versions;
- normalization and grammar profile versions;
- safety and age/mode routing profile versions;
- compatibility result/bounds;
- verified offline pack context when applicable;
- no draft relation or restricted operator evidence.

The operation must not make stale/offline data appear current and remains subject to `ODG-LINK-006`.

## 11. ResolutionResult contract proposal

A future response/event model should keep these axes separate:

1. baseline semantic `resolution_type`;
2. safety decision;
3. age/mode/language routing decision;
4. content availability;
5. effective access decision reference;
6. approved episode/fallback reference;
7. exact deterministic provenance.

Required provenance families:

- Session, selection-set, submission and submitted version;
- combination signature, normalization, grammar and constraint versions;
- relation/truth and safety rule references;
- age/mode/language route versions;
- release, projection, Linker rule and content manifest versions;
- offline pack version when applicable;
- result ID/version, input fingerprint, idempotency, correlation and audit refs.

## 12. Event contract gap

Existing `CardCombinationResolved.payload.schema.json` requires:

- `session_id`;
- `concept_ids`;
- baseline `resolution_type`;
- nullable `episode_id`.

It lacks the Phase 3 provenance families above. It also permits a safety-blocked result without an explicit schema constraint forcing `episode_id=null`.

A future versioned event contract must define:

- compatibility and consumer migration;
- impossible field combinations;
- per-Session ordering and deduplication;
- requester-safe versus audit projections;
- retention/minimization;
- exactly-once business effect with retryable event delivery.

No Event Catalogue or JSON Schema is modified here.

### 12.1. FRS event disposition

The existing payload is classified `LEGACY_INSUFFICIENT_FOR_FRS_RUNTIME`. A future compatible event version is mandatory before implementation and must carry the provenance families in sections 11, 12 and 17. Until that contract exists:

- no consumer may treat the current event as proof of deterministic resolution;
- no offline, safety or access decision may be reconstructed from missing fields;
- no Session success transition may be implemented from a partial event;
- FRS approval means the gap and required versioned payload are accepted, not that the current schema is production-ready.

### 12.2. Transport-neutral safety outcome

`SAFETY_BLOCKED` is one canonical non-overridable domain outcome regardless of whether a future API binding represents it as an HTTP `200` typed result or an HTTP `403` typed error.

Both bindings must satisfy the same invariants:

- safety is evaluated before age/mode;
- `episode_id` and playable route are absent;
- client truth/safety/episode fields are ignored or rejected;
- the Session cannot enter a playable state;
- safe action and audit provenance are preserved;
- retry cannot transform the same pinned tuple into an allow outcome.

The final HTTP binding remains an identified API-owner gap. It no longer changes domain semantics or state-machine behavior.

## 13. Phase 3 owner blockers

- `OD-023`, `OD-024`, `OD-025`.
- `ODG-LINK-001` through `ODG-LINK-006`.
- Contract owner review of 200-versus-403 safety mapping.
- Privacy/Legal approval for ResolutionResult/audit retention.

## 14. Phase 4 local offline contract boundary

Phase 4 does not add an HTTP route. It proposes a versioned local/cross-module contract named `OfflineScanLinkerContext` that must be created only from the one atomically `ACTIVE`, verified and compatible pack generation.

Minimum logical fields:

- pack ID/version, generation ID and active-pointer version;
- manifest version/digest, file-set digest and verification result/version;
- release ID/version plus minimum application and minimum-safe version decisions;
- public-card mapping and physical-edition/status projection versions/digests;
- RelationProjection, LinkerRuleSet, normalization/grammar, truth/safety and age/mode/language routing versions/digests;
- approved fallback catalogue version/digest;
- highest trusted recall version observed on device, exact applied scope and enforcement severity;
- access/license decision reference without license token;
- immutable `SessionContentLease` reference and validity boundary;
- correlation/audit context and context fingerprint.

The context must never expose or search staging, partial, failed, quarantined, recalled, revoked or retained non-active generations. Missing or mismatched data fails safely; no component may be filled from another generation/release or last-known-good store.

## 15. Manifest semantic-binding gaps

The current `content-pack-manifest.schema.json` can enumerate files, digests and a signature, but it does not canonically bind the semantic roles required by offline Scan/Linker: public-card mapping, physical-edition status, RelationProjection, LinkerRuleSet, safety/routing/fallback profiles, recall state, manifest digest and minimum-safe application version.

The current `release-manifest.schema.json` item types do not identify relation projections, Linker rules or public-card mapping artifacts. A future versioned contract task must define these bindings and perform compatibility analysis. This BA task does not edit either schema.

## 16. Recall reconciliation contract gap

A cross-module contract is required to:

1. compare the pinned context with the highest trusted recall version observed locally;
2. apply recall to the exact pack/release/edition/mapping/rule/asset/content scope;
3. block a new affected start until reconnect reconciliation completes;
4. notify Play Session of `CRITICAL_IMMEDIATE`, `HIGH_SAFE_BOUNDARY` or `STANDARD_BLOCK_NEXT_START`;
5. avoid claiming global recall freshness while disconnected.

Scan and Linker do not decide active-session termination or `SCREEN_HANDOFF`.

## 17. Offline event provenance gap

A future versioned `CardCombinationResolved` payload needs:

- pack/generation IDs and active-pointer version;
- manifest/file-set digests and verification result/version;
- local mapping/status, projection/rule/safety/routing/fallback versions;
- highest observed and applied recall versions/scope;
- `SessionContentLease` reference and offline context fingerprint.

It must not contain license tokens, raw local paths, raw public codes or restricted safety/rule bodies. The existing event schema lacks these fields and is not modified here.

## 18. Phase 4 owner blockers

- `OD-021`: final public-metadata cache trust profile.
- `ODG-LINK-005`: valid semantic relation without episode/fallback behavior.
- `ODG-LINK-006`: exact active-generation treatment is inherited, but the canonical manifest/local contract is still absent.
- `ODG-OFF-001`: mapping/status coverage and versioned local contract.
- `ODG-OFF-002`: numeric recall freshness/disconnected-duration policy.
- `ODG-OFF-003`: cross-pack/multi-release combination policy.

## 19. Phase 5 internal Operator Linker boundary

Phase 5 identifies internal contracts but does not name or add public HTTP routes. Route shape, API version and placement require a separate contract task.

Required operation families:

1. relation draft read/create/save/validate/submit-to-review;
2. versioned golden catalogue read and deterministic golden run;
3. minimized unresolved queue query/claim/link/refresh;
4. exact read-only rule/projection/release comparison;
5. exact-scope read-only recall-impact assessment.

Every mutation requires expected resource/authorization versions, idempotency, correlation and mandatory audit/outbox. No operation in O-008 may approve, publish, activate, rollback, issue recall or clear recall.

## 20. Relation draft and validation gap

Minimum logical request:

- opaque relation/draft/parent IDs and expected versions;
- explicit changed field groups and evidence references;
- command intent, assignment and current authorization context;
- idempotency/correlation.

Minimum response:

- committed draft/version or stable prior outcome;
- field validation and review-eligibility evidence;
- current immutable released reference;
- no approval, publication or runtime-eligibility flag controlled by the client.

Released relations are read-only. A change creates a new draft lineage.

## 21. Golden catalogue and run gap

A future versioned contract must pin:

- golden-set ID/version/digest and case membership;
- fixture/source classification and expected axes;
- draft/projection/rule/normalization/grammar/truth/safety/routing/language/release/recall versions;
- runner/schema versions and input fingerprint.

The response must return immutable per-case/axis outcomes and output fingerprint. `PASSED` is evidence for the exact tuple only; it cannot approve or publish.

The current `tests/golden/linker_golden_set.csv` lacks this governance/provenance and is not modified by Phase 5.

## 22. Unresolved queue gap

No canonical intake event, dedupe key, threshold, priority, SLA, closure or retention contract exists.

A future minimized response may include an opaque queue item/version, deterministic signature reference, observed release/projection/rule versions, aggregate count/time buckets, assignment and linked-draft reference. It must exclude child/Household identity, camera frame, activation code, license token and unrestricted Session/prompt data.

Linking a draft does not create relation truth or resolve the queue item. Semantic resolution can be observed only from a compatible published release.

## 23. Comparison and recall-impact gaps

Rule/release comparison is read-only and pins both complete tuples. Missing/restricted/stale evidence remains explicitly unknown. The operation cannot select an active/rollback/publish target.

Recall-impact assessment pins a trusted recall version/scope and returns affected, unaffected and unknown relation/rule/release/pack/content/golden/queue dependencies. Incomplete evidence blocks a conclusion. O-008 cannot issue, broaden, narrow, clear or supersede recall; action belongs to O-027/Safety and the governed release workflow.

## 24. Phase 5 blockers

- `OD-061`: independent release approver.
- `ODG-LINK-001`, `ODG-LINK-004`, `ODG-LINK-005`.
- `ODG-OPS-LINK-001`: golden catalogue governance.
- `ODG-OPS-LINK-002`: unresolved queue contract.
- `ODG-OPS-LINK-003`: relation-specific permissions and separation.
- `ODG-OPS-LINK-004`: recall-impact completeness/restricted projection.
