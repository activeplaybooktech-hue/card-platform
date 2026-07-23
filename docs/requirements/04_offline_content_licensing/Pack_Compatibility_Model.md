# Pack Compatibility Model

- Status: `P0_PROVISIONAL_PRODUCT_OWNER_SIGNED`
- Owner: `MOD-PACK`, consuming Platform/Release facts

## Compatibility decision

`PackCompatibilityDecision` là derived evaluation, không phải entitlement:

```text
pack release constraints
+ app build/platform capabilities
+ device capability profile
+ active release/minimum-safe-version
+ format/codec support
= COMPATIBLE | UPDATE_APP_REQUIRED | DEVICE_UNSUPPORTED | RELEASE_BLOCKED | UNKNOWN
```

`UNKNOWN` fail closed cho install/activation của target mới nhưng không tự xóa active compatible version.

## Input facts

| Fact | Source | Trust |
|---|---|---|
| Pack/release/min app version | Signed pack/release manifest | Verify signature/version |
| Current app build/platform | Platform adapter | Local evidence; server may validate |
| Device capability class | Platform capability adapter | Do not use spoofable marketing name alone |
| Required codecs/formats/features | Pack manifest | Allowlisted/versioned |
| Recall/minimum-safe-version | Release/Safety projection | Signed/versioned, precedence over cache |
| Available storage | OS adapter | Volatile estimate, recheck before commit |

## Rules

1. Compatibility does not grant entitlement or Offline License.
2. Eligibility requires both authorization and compatibility; either may independently deny.
3. `min_app_version` comparison uses a canonical platform ordering value, not display text.
4. Unknown required codec/format blocks activation of target version.
5. Delta update additionally requires exact compatible base version/digest.
6. Rollback target must remain compatible and not fall below minimum-safe-version.
7. Compatibility result records input versions for explanation and audit.
8. Device capability detail shown to users must be bounded and non-fingerprinting.
9. Release owns signed minimum app version; Safety may publish a higher signed exact-scope minimum-safe-version. The stricter effective value wins.
10. P0 uses tiered runtime capability checks and never trusts a marketing device model name alone.

## P1/release decisions

- Device class/codec allowlist.
- Offline media quality/bitrate.
- School-managed-device profile.
