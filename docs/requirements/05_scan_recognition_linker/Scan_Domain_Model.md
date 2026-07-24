# Scan Domain Model — Phase 1

- Status: `DRAFT_FOR_OWNER_REVIEW`
- Scope: `UC-SCAN-001`
- Implementation: `LOGICAL_MODEL_ONLY`

## 1. Aggregate boundary

```text
PublicCardReference
  └─decode→ CardRecognitionCandidate (ephemeral)
       └─resolve→ PhysicalCardID + PhysicalEditionReference
            └─validate→ ReleaseCompatibility + RecallDecision
                 └─accept→ CardSelection
                      └─mutate→ CardSelectionSet(version)
```

Scan tạo selection input; Scan không resolve relation, không chọn episode và không cấp quyền.

## 2. Concepts

| Concept | Required logical fields | Invariants | Persistence |
|---|---|---|---|
| `PublicCardReference` | `format_profile`, `normalized_value`, `decoder_version` | Công khai; không phải secret/ownership proof | Raw value chỉ tồn tại đủ để lookup; log phải mask/hash theo approved policy |
| `PhysicalCardID` | `physical_card_id` | Opaque, stable, không chứa PII | Authoritative ở `MOD-PHYSICAL` |
| `PhysicalEditionReference` | `edition_id`, `edition_version`, `card_master_version_id`, `status_projection_version` | Mapping phải trỏ edition đã phát hành | Projection read-only trong Scan |
| `CardRecognitionCandidate` | `candidate_id`, `normalized_reference`, `detected_at`, `confidence_category`, `decoder_version` | Chưa phải fact; không được dùng để cấp quyền | Ephemeral only |
| `ReleaseCompatibility` | `edition_id`, `digital_release_id`, `compatibility_result`, `policy_version` | Cùng input/version cho cùng kết quả | Có thể cache nếu integrity profile được duyệt |
| `CardSelection` | `selection_id`, `physical_card_id`, `edition_id`, `source`, `ordinal`, optional approved `selection_role`, `validated_at`, validation versions | Chỉ tạo sau mapping + edition/recall/compatibility pass; role chờ OD-023 | Thuộc CardSelectionSet nếu persisted |
| `CardSelectionSet` | `selection_set_id`, `session_id/context_id`, `version`, `status`, ordered `selections`, constraint/grammar versions, `updated_at` | Không duplicate active PhysicalCardID; version tăng đơn điệu; submitted snapshot immutable | Logical aggregate tại `MOD-SCAN`/`MOD-SESSION` boundary |

## 3. Selection sources

Allowed logical values:

- `CAMERA`
- `MANUAL`
- `DIGITAL_LIBRARY`

`HYBRID` là aggregate provenance được derive khi active items có hơn một source category; không phải item-level source. Selection source chỉ mô tả provenance của thao tác. Nó không thay đổi truth, safety, ownership hoặc entitlement.

## 4. Validation pipeline

1. Decode locally into candidate.
2. Normalize using the published decoder profile.
3. Resolve candidate to authoritative public-card projection.
4. Verify mapping integrity/version.
5. Read Physical Edition projection.
6. Block non-runtime, suspended/recalled, or incompatible result according to released policy.
7. Apply duplicate guard against the current CardSelectionSet version.
8. Add selection with source and validation provenance.

Không bước nào được bỏ qua chỉ vì item đến từ manual selection.

## 5. Duplicate identity

Duplicate key ở Phase 1:

```text
selection_set_id
+ selection_set_version/window context
+ normalized physical_card_id
```

Exact time window là versioned policy, không phải constant trong requirement. Concurrent add của cùng identity phải có một winner hoặc trả current version; không được tạo hai selection.

## 6. Versioning

- Public mapping có `mapping_version`.
- Edition status có `status_projection_version`.
- Compatibility có `policy_version` và `digital_release_id`.
- CardSelection ghi các version đã dùng.
- CardSelectionSet có monotonic `version`.
- Reorder/role assignment tạo version mới; không sửa submitted snapshot.
- Submission khóa exact set version, total order, source provenance và constraint/grammar profile versions.
- Retry command phải ràng buộc intent fingerprint; cùng idempotency key khác payload là conflict.

## 7. Boundary with entitlement

`EffectiveAccessDecision` không thuộc Scan aggregate. Public metadata có thể hiển thị availability hint đã được authorize, nhưng:

- không ghi entitlement vào PublicCardReference;
- không xem scan success là access success;
- không tạo ownership;
- không đưa claimant/Household data vào mapping response;
- capability sử dụng nội dung phải được `MOD-ENT` đánh giá độc lập.

## 8. Boundary with Linker and Play Session

Output duy nhất cho downstream là immutable submitted CardSelectionSet version đã validation. Session nhận submission và transition `CARD_SELECTION → CARD_RECOGNITION`; Linker Resolution, ResolutionResult, episode, player state và `SCREEN_HANDOFF` vẫn nằm ngoài model này.

## 9. Open decisions

- `[OWNER DECISION REQUIRED] OD-020`: presentation/capture mode single-card hay multi-card.
- `[OWNER DECISION REQUIRED] OD-021`: cache signature, key rotation và stale behavior.
- `[OWNER DECISION REQUIRED] OD-022`: supported code standard/profile.
- `[OWNER DECISION REQUIRED] OD-023`: role grammar/order semantics.
- `[OWNER DECISION REQUIRED] OD-024`: maximum combination length per age.
