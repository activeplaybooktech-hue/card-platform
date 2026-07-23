# Offline Implementation Dependency Graph

- Status: `PLANNING_BASELINE_APPROVED`
- Baseline: `OFFLINE-CONTENT-LICENSING-1.0`
- Authority: approved implementation-package plan

## Dependency graph

```mermaid
flowchart TD
    CR["CR-OCL-IMP-001..008 and human gates"] --> CON["CON-01 OpenAPI; CON-02 Schema/Event/Error"]
    CON --> DAT["DAT-01 physical data; AUTH-01 authorization/RLS"]
    CON --> FLP["FLT-01 persistence; FLT-05 license/trusted time"]
    DAT --> API["API-01..05 Core API"]
    CON --> WRK["WRK-01 pack builder; WRK-02 validator/signing ports"]
    API --> WEB["WEB-01/02 Operator Console"]
    WRK --> WEB
    FLP --> STO["FLT-02 storage"]
    STO --> DLM["FLT-03 download manager"]
    DLM --> BG["FLT-04 background coordination"]
    FLP --> VER["FLT-06 manifest/integrity"]
    DLM --> VER
    VER --> ACT["FLT-07 atomic install"]
    ACT --> UR["FLT-08 update/rollback"]
    API --> RUN["FLT-09 recall/runtime/session lease"]
    FLP --> RUN
    UR --> RUN
    RUN --> UI["FLT-10 F-026 UI"]
    CR --> UI
    CON --> TST["TST-01 contract/state tests"]
    DAT --> TST2["TST-02 API/data/RLS tests"]
    RUN --> TST3["TST-03 mobile reliability/security"]
    UI --> TST4["TST-04 Gherkin/E2E/visual"]
    WEB --> TST4
    TST --> REL["REL-01 release/rollback readiness"]
    TST2 --> REL
    TST3 --> REL
    TST4 --> REL
    API --> OBS["OBS-01 observability/audit"]
    WRK --> OBS
    RUN --> OBS
    OBS --> REL
    REL --> TRC["TRC-01 implementation traceability"]
```

## Ordered delivery waves

| Wave | Tasks | Entry gate | Exit gate |
|---|---|---|---|
| 0 | `CR-OCL-IMP-001..008` | Package approved | Required owners accept, reject or narrow each CR |
| 1 | `CON-01`, `CON-02` | Applicable CR accepted | Versioned contracts, compatibility analysis and vectors ready |
| 2 | `DAT-01`, `AUTH-01`, `FLT-01`, `FLT-05` | Contract types stable | Server/local persistence and authorization boundaries proven |
| 3 | `API-01..05`, `WRK-01/02`, `FLT-02..04`, `FLT-06` | Persistence ports ready | Delivery, build and verification slices testable |
| 4 | `FLT-07..09` | Verification and local transaction primitives ready | Atomic activation, update/rollback and runtime safety proven |
| 5 | `WEB-01/02`, `FLT-10` | Canonical screen and human visual gates satisfied | UI implementation evidence complete |
| 6 | `TST-01..04`, `OBS-01` | Integrated slices available | Hard tests, observability and privacy evidence pass |
| 7 | `REL-01`, `TRC-01` | Test evidence complete | Rollback exercise and end-to-end traceability complete |

## Forbidden dependency inversions

- Flutter, Operator Console and workers must not call a storage/CDN/signing provider directly.
- `MOD-PACK` must not call a local ownership write or create `OwnershipRight`.
- Device state must not become an Effective Entitlement source.
- `DownloadJob` must not depend on `InstalledPack.ACTIVE` as its completion state.
- Child Runtime must not depend on staging, partial, failed or quarantined paths.
- Telemetry must not be used as state authority.
- UI visibility must not replace Core API authorization.

## Parallelizable work

After Wave 1, Flutter local ports, Core API module skeletons, synthetic pack-builder ports and test-vector harnesses may proceed in parallel. Activation cannot complete before local crash-consistent persistence and verifier receipts exist. Operator UI cannot start before `CR-OCL-IMP-006`; production golden work cannot start before recorded human visual approval.
