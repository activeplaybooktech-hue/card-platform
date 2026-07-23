# Offline Content & Licensing — Journey Map

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED; TECHNICAL_REVIEW_PASSED`
- Use Case: `UC-PACK-001`
- Scope: Parent, device background workflow, Child Runtime and Operator

## End-to-end lifecycle

```text
PublishedRelease
  -> OfflinePackDefinition
  -> OfflinePackRelease(BUILDING)
  -> immutable signed OfflinePackManifest
  -> human distribution approval
  -> OfflinePackRelease(PUBLISHED)
  -> EffectiveEntitlementDecision
  -> OfflineLicense
  -> DownloadIntent
  -> DownloadJob
  -> IntegrityVerification
  -> InstalledPackVersion(staged)
  -> atomic activation
  -> InstalledPack(ACTIVE)
  -> offline runtime
  -> update / rollback / recall / removal
```

Release approval, Effective Entitlement và DeviceRegistration vẫn thuộc các module nguồn. Offline module chỉ dùng immutable reference/version.

## Parent journey

| Stage | Parent goal | System evidence | Recovery | Trust requirement |
|---|---|---|---|---|
| Discover | Biết pack nào có thể tải và vì sao | Eligibility reason, source category, compatibility, size estimate | Refresh rights/status | Không trộn “đã mua”, “được chia sẻ”, “đã cài” |
| Decide | Chọn Wi-Fi/mobile data, background và storage | Network class, estimated bytes, space needed, policy | Pause/back | Không bật mobile data hoặc auto-delete ngầm |
| Download | Theo dõi tiến độ và biết app chưa treo | Per-pack progress, current phase, pause/cancel | Resume/retry | Signed URL không được trình bày như license |
| Verify/install | Hiểu rằng nội dung đang được kiểm tra | Plain-language verification/install state | Retry/keep old version | Không dùng security theatre; old active stays safe |
| Ready | Biết version nào đang active/offline-ready | Active version, last checked, license window category | Open Parent details | Không claim “vĩnh viễn” từ local cache |
| Update | Cập nhật mà không phá pack đang dùng | Old version safe, activation deferred while pinned | Retry/rollback | Không activate giữa session |
| Problem | Xử lý expiry, revoke, recall hoặc corruption | Exact safe category and affected scope | Reconnect, restore, support | Không xóa silent; no unapproved legal/safety claim |
| Remove | Giải phóng dung lượng có chủ đích | Bytes freed, rights retained, restore availability | Cancel/restore | Confirmation; active/LKG/pinned guards |

## Device background journey

```text
Eligibility snapshot
  -> reserve storage
  -> create idempotent intent/job
  -> acquire/refresh access references
  -> download/resume parts
  -> verify manifest then all declared assets
  -> materialize immutable staged version
  -> wait for session-safe activation
  -> compare-and-swap active version
  -> acknowledge receipt/status
```

Crash ở bất kỳ bước nào phải recover từ durable state; không suy ra success từ file presence.

## Child Runtime journey

Child Runtime chỉ nhận một trong các projection:

| Projection | Child behavior | Parent behavior |
|---|---|---|
| `ACTIVE_USABLE` | Dùng local released content; không autoplay | Có thể xem trạng thái offline |
| `SAFE_FALLBACK` | Static/local caregiver prompt rồi `SCREEN_HANDOFF` | Parent xử lý kỹ thuật sau |
| `SAFE_STOP_REQUIRED` | Dừng bình tĩnh tại safe boundary | Parent gate mở hướng dẫn |

Không đưa price, subscription, license token/code, checksum, storage jargon, provider hoặc recall investigation detail vào Child Play.

## Operator journey

```text
Create definition
  -> select PublishedRelease and asset groups
  -> build
  -> validate manifest/assets/compatibility
  -> submit review
  -> independent human approval
  -> publish/canary
  -> observe aggregate distribution/integrity
  -> pause/resume/revoke/recall/retire through authorized workflow
```

Agent có thể đề xuất/build/evaluate nhưng không approve, publish, revoke, recall hoặc rotate production key.

## Cross-journey race catalogue

| Race | Required winner/behavior |
|---|---|
| Duplicate download requests | Một active job lineage; identical replay returns existing outcome |
| Resume versus URL expiry | Refresh access reference; preserve verified parts |
| Download versus member/device revoke | Stop before install/activation after newer authorization version observed |
| Download versus recall | Recall wins; target quarantined/cancelled |
| Verification versus manifest supersession | Exact pinned manifest completes or fails; never mix versions |
| Activation versus active-session start | Session pins either old or new complete version, never partial |
| Update activation versus current session | Defer activation if version switch can affect the session |
| Cleanup versus active/LKG/session pin | Pin/LKG guard wins |
| License refresh versus revoke | Higher monotonic revocation version wins |
| Rollback versus recall | Recalled target is ineligible |
