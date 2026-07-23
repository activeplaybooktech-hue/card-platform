# Offline Content & Licensing — NFR Measurement Plan

- Status: `P0_MEASUREMENT_PLAN_PROVISIONAL_PRODUCT_OWNER_SIGNED`
- Scope: measurement design only; no approved SLA/SLO is created here.
- Baseline rule: a numeric value is not binding unless the Product Owner and accountable engineering/security owners approve it against representative device and network evidence.

## Measurement principles

1. Measure cold and warm paths separately on the minimum, median and high-end supported device classes.
2. Use synthetic, non-child fixtures with small, median and large representative packs.
3. Record pack version, manifest version, app version, device class, OS, network class, power mode and whether the test is foreground/background.
4. Report percentiles and failure distributions; averages alone are insufficient.
5. Do not log Offline License tokens, child identifiers, raw asset URLs, exact device fingerprints or child activity history.
6. Every `[PROPOSED PILOT TARGET]` remains non-binding until benchmark evidence and an Owner Decision exist.

## Measurement catalogue

| NFR ID | Metric | Measurement method | Required segmentation | Target status | Approval dependency |
|---|---|---|---|---|---|
| OCL-NFR-001 | Pack manifest size | Serialized signed manifest bytes and transfer bytes | asset count; metadata schema/version | `[MEASUREMENT REQUIRED]` | Versioned contract implementation; P0 uses per-asset objects |
| OCL-NFR-002 | Total pack size | Sum declared sizes versus bytes downloaded and installed | pack class; media mix; quality profile | `[MEASUREMENT REQUIRED]` | Pack/quality/storage policy |
| OCL-NFR-003 | Download start latency | Intent accepted to first verified byte; report p50/p95/p99 | network class; fresh/refreshed URL; foreground/background | `[PROPOSED PILOT TARGET]` pending benchmark | Provider-neutral delivery contract |
| OCL-NFR-004 | Resume success rate | Resumes that reach verification without restarting already verified parts divided by eligible resumes | interruption type; app/OS restart; URL refresh | `[PROPOSED PILOT TARGET]` pending benchmark | Chunk/range and resume policy |
| OCL-NFR-005 | Checksum verification time | Start of full file-set verification to terminal receipt | bytes; file count; algorithm; device class; thermal/power state | `[MEASUREMENT REQUIRED]` | Benchmark Ed25519/RFC 8785/SHA-256 P0 profile |
| OCL-NFR-006 | Install time | Verified staging ready to atomic-activation eligibility | pack size; file count; file-system class | `[MEASUREMENT REQUIRED]` | Platform install implementation |
| OCL-NFR-007 | Activation time | Activation transaction start to durable pointer/receipt commit | fresh install; update; rollback; contention | `[PROPOSED PILOT TARGET]` pending benchmark | Atomic registry design |
| OCL-NFR-008 | Local content start time | User action to first usable local frame/audio-ready signal | cold/warm start; asset type; pack size; device class | `[PROPOSED PILOT TARGET]` pending UX benchmark | Runtime performance budget |
| OCL-NFR-009 | Storage overhead | Peak staging plus installed bytes divided by declared active pack bytes | install/update/rollback path; one retained LKG | `[MEASUREMENT REQUIRED]` | OCL-OD-013 and OCL-OD-022 signed; numeric reserve remains measured |
| OCL-NFR-010 | Battery impact | Battery or energy consumed per download/verify/install workload | device class; network; screen state; thermal mode | `[MEASUREMENT REQUIRED]` | Supported-device laboratory method |
| OCL-NFR-011 | Bandwidth efficiency | Transferred bytes versus useful verified bytes | fresh/resume/retry/full update | `[MEASUREMENT REQUIRED]` | Exact HTTP Range identity under OCL-OD-011; provider remains P1 |
| OCL-NFR-012 | Memory usage | Peak and steady resident memory during verify/install/runtime | pack/media class; concurrency; device class | `[MEASUREMENT REQUIRED]` | Runtime/platform budget |
| OCL-NFR-013 | Background behavior | Completion, pause and recovery distribution under OS restrictions | OS/version; power saver; app lifecycle; network policy | `[MEASUREMENT REQUIRED]` | OCL-OD-006..009 signed; platform behavior remains measured |
| OCL-NFR-014 | Update success rate | Eligible update plans reaching activation without losing prior LKG divided by attempts | full update; pack class; device/network/storage class | `[PROPOSED PILOT TARGET]` pending pilot | Auto-update off and no-delta P0 are signed; numeric target needs evidence |
| OCL-NFR-015 | Rollback time | Rollback request to durable safe active pointer | trigger; target state; device class | `[PROPOSED PILOT TARGET]` pending incident exercise | One LKG and recall severity are signed; numeric objective needs evidence |
| OCL-NFR-016 | License refresh latency | Refresh request to signed result; report allow/deny separately | source type; network; cache state; revocation version | `[PROPOSED PILOT TARGET]` pending service benchmark | Inherited source/risk TTL; numeric performance target needs evidence |
| OCL-NFR-017 | Offline startup time | Process start to local authorization and pack-health decision | valid/expired/indeterminate license; cold/warm start | `[PROPOSED PILOT TARGET]` pending device benchmark | OCL-OD-003 trusted-time behavior signed; numeric target needs evidence |
| OCL-NFR-018 | Integrity incident rate | Integrity failures per verified downloads and per active-version health checks | reason category; pack/version; build cohort; device class | `[MEASUREMENT REQUIRED]` | Incident taxonomy and telemetry retention |

## Test environments

- Supported-device method: signed tiered capability profiles under `OCL-OD-027`; exact numeric/device floor requires benchmark evidence and a versioned Release/Platform value.
- Representative network profiles: offline, constrained, metered, normal Wi-Fi and interrupted transfer; numeric shaping values require engineering approval.
- Pack fixtures: deterministic manifests and assets with known digest, size, missing/extra/path-traversal/corruption variants.
- Time fixtures: normal progression, wall-clock rollback/forward, reboot, stale revocation version and reconnect.
- Storage fixtures: sufficient, near-threshold, reduced during download, pinned active generation and retained rollback generation.

## Measurement gates

1. Baseline: run repeatable tests before selecting pilot targets.
2. Pilot: propose numeric targets with distributions and confidence interval.
3. Owner/engineering review: approve, revise or reject each target.
4. Contract/release gate: only approved values may be promoted to SLO/SLA or release criteria.
5. Regression: compare by device/pack/network cohort; never conceal tail failures in a global average.

## Open measurement decisions

All P0 behavioral decisions referenced by this plan are closed or Product Owner-signed provisional. The following remain non-binding measurement or P1 decisions: exact device-tier thresholds, representative pack size classes, numeric performance/SLA targets, telemetry retention duration, media quality/codec policy and provider procurement. No implementation may infer a numeric SLA or broaden P0 behavior from a proposed pilot target.
