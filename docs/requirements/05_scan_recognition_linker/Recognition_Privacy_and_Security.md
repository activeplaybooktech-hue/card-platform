# Recognition Privacy and Security — Phase 1

- Status: `DRAFT_FOR_PRIVACY_SECURITY_REVIEW`
- Scope: `UC-SCAN-001.01; UC-SCAN-001.02; UC-SCAN-001.04`
- Production policy: `NOT APPROVED`

## 1. Privacy objective

Nhận diện thẻ mà không biến camera thành kênh thu thập hình ảnh. Khung hình chỉ là input tạm thời cho decoder trên thiết bị; public card mapping và selection provenance phải được tối thiểu hóa.

## 2. Data-flow boundary

```text
Camera frame
  → volatile device buffer
  → local decoder
  → normalized public reference
  → authorized mapping lookup
  → edition/recall/compatibility check
  → selection metadata

Camera frame ─X→ storage
Camera frame ─X→ telemetry/log
Camera frame ─X→ network upload by default
```

## 3. Data classification

| Data | Classification | Allowed use | Forbidden use | Retention |
|---|---|---|---|---|
| Camera frame/buffer | `SENSITIVE_TRANSIENT_SENSOR_DATA` | Local decode while camera active | Persist, thumbnail, analytics, default upload | `0` after decode/lifecycle release; implementation must prove buffer release |
| Public card raw value | `PUBLIC_IDENTIFIER_WITH_LINKABILITY_RISK` | Mapping lookup | Ownership proof, activation, full-value log | Request lifetime; persisted form requires approved minimization |
| Masked/hash correlation value | `PSEUDONYMOUS_OPERATIONAL` | Duplicate/security diagnosis if approved | Cross-context tracking | Bounded policy pending Privacy |
| Recognition outcome category | `OPERATIONAL_TELEMETRY` | Reliability metrics | Raw frame/value or child data | Bounded telemetry policy |
| Edition/status/version | `PUBLIC_RELEASE_METADATA` | Safety/compatibility validation | Infer claimant/ownership | Release lifecycle |
| Selection metadata | `FAMILY_RUNTIME_DATA` | Current authorized session/context | Advertising, child profiling, ownership grant | Session/runtime retention pending Play policy |

## 4. Permission and consent

- Camera permission được hỏi đúng lúc sau lời giải thích ngắn.
- OS permission grant chỉ cho phép capture cục bộ trong flow hiện tại.
- Permission không phải consent cho upload, diagnostic, support attachment hoặc model training.
- Người dùng có thể từ chối và đi thẳng tới manual selection.
- ChildProfile không phải consent authority.
- App background/route exit/explicit stop phải release camera.

## 5. Diagnostic exception

Diagnostic upload không thuộc Phase 1 production baseline. Nếu Product Owner mở scope sau này, tối thiểu phải có:

1. Adult-initiated action.
2. Separate, revocable, purpose-specific consent.
3. Preview và khả năng bỏ ảnh.
4. Redaction/minimization trước upload.
5. Allowed file/type/size rules.
6. Encryption, restricted access và audit.
7. Approved retention/deletion receipt.
8. Không dùng cho training hoặc mục đích khác nếu chưa có consent/pháp lý riêng.

Không có đủ các điều kiện trên thì fail closed và chỉ thu telemetry category không chứa hình.

## 6. Logging and telemetry deny list

Không ghi:

- camera frame, thumbnail hoặc crop;
- full Public Card ID/public code;
- activation secret hoặc private pack code;
- raw child data, nickname, age exact hoặc media;
- access token, session token, precise location;
- claimant, owner hoặc Household inferred từ public identifier;
- decoder/provider debug dump có thể tái tạo frame.

## 7. Cache integrity

Cache public metadata chỉ được dùng khi:

- artifact có provenance và immutable version;
- signature/integrity verification thành công;
- release/compatibility scope khớp;
- expiry/stale/rollback behavior được xác định;
- recall overlay mới hơn không bị cache cũ che khuất.

`[OWNER DECISION REQUIRED] OD-021` chặn signature profile, trust root, rotation, revocation và grace policy cuối cùng.

## 8. Threat controls

| Threat | Control |
|---|---|
| Frame persistence ngoài ý muốn | Volatile buffer, lifecycle release, no screenshot/cache path, negative tests |
| Public code replay để claim | Tách activation secret; backend từ chối Public ID trong entitlement claim |
| Code tampering/spoofing | Versioned decoder profile, authoritative mapping, integrity check |
| Stale cache bỏ qua recall | Signed recall/status overlay, version monotonicity, fail closed |
| Duplicate selection | Debounce + aggregate uniqueness + optimistic version |
| Enumeration | Rate limit/purpose binding, requester-safe response, no claimant data |
| Telemetry re-identification | Category-only events, identifier masking and bounded retention |
| Background capture | Foreground/visibility lifecycle guard and explicit camera close |

## 9. Review gates

- Privacy Owner phê duyệt classification, retention và telemetry allowlist.
- Security Owner phê duyệt cache integrity/anti-enumeration controls.
- Product Owner quyết định `OD-020…022`.
- Accessibility reviewer xác minh manual path và permission copy.
- Không gate nào được Codex tự đánh dấu approved.
