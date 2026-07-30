# Identity Household Golden Review Candidates

Status: `PENDING_HUMAN_REVIEW`

The 40 `__v3.png` files are the current deterministic implementation-review
candidates for the 10 applicable F-001 states at `360x800`, `390x844`,
`430x932` and `1024x1366`. The `__v1.png` and `__v2.png` batches are retained
only as superseded implementation evidence. No batch is an approved visual
regression baseline.

The approved-reference inputs remain the 40 `__v4.png` files under
`design/screens/identity-household/F-001`; this render command does not rewrite
those design files.

Source:

- `lib/features/identity/bootstrap/presentation/identity_bootstrap_screen.dart`
- `test/features/identity/bootstrap/identity_bootstrap_golden_test.dart`

The v3 harness loads the owner-authorized Be Vietnam Pro Variable binary from
`ap_design_system`. It performs no runtime or network font fetch. Review still
fails closed unless the Material Icons file is supplied from the installed
Flutter SDK.

Render command used on `2026-07-24`:

```powershell
flutter test test/features/identity/bootstrap/identity_bootstrap_golden_test.dart --update-goldens --dart-define=AP_GOLDEN_REVIEW=true --dart-define=AP_GOLDEN_MATERIAL_ICONS_PATH=D:/DevTools/ActivePlaybook/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf
```

Local render-input checksums:

| Input                       | SHA-256                                                            |
| --------------------------- | ------------------------------------------------------------------ |
| `BeVietnamPro[wght].ttf`    | `2E7F074803B2252224A55EBC3112D19E2E844B5EDEE4DCF1E91E254F78E69F4C` |
| `MaterialIcons-Regular.otf` | `D9865B671A09D683D13A863089D8825E0F61A37696CE5D7D448BC8023AA62453` |

A reviewer using different font bytes must treat the output as a new candidate
batch and record the new checksums. The existing design `__v4.png` references
are not rewritten by this harness. Human approval is required before copying
any candidate into an approved baseline location.

## F-004 Passkey verification

Status: `PENDING_HUMAN_REVIEW`

The 48 `F-004__*__v1.png` files are deterministic implementation-review
candidates for 12 applicable states at `360x800`, `390x844`, `430x932` and
`1024x1366`. They are rendered directly from
`PasskeyVerificationView`; they do not replace the approved-reference inputs in
`design/screens/identity-household/F-004` and are not an approved visual
regression baseline.

Source:

- `lib/features/identity/passkey_verification/presentation/passkey_verification_screen.dart`
- `test/features/identity/passkey_verification/passkey_verification_golden_test.dart`

Render command used on `2026-07-27`:

```powershell
flutter test test/features/identity/passkey_verification/passkey_verification_golden_test.dart --update-goldens --dart-define=AP_GOLDEN_REVIEW=true --dart-define=AP_GOLDEN_MATERIAL_ICONS_PATH=D:/DevTools/ActivePlaybook/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf
```

The F-004 batch uses the same pinned input checksums recorded above. Human
approval remains required before any baseline promotion.

## F-005 Email code verification

Status: `PENDING_HUMAN_REVIEW`

The 32 `F-005__*__v1.png` files are deterministic implementation-review
candidates for 8 applicable states at `360x800`, `390x844`, `430x932` and
`1024x1366`. They are rendered directly from `EmailOtpVerificationView`; they
do not replace the reference inputs in `design/screens/identity-household/F-005`
and are not an approved visual regression baseline.

Source:

- `lib/features/identity/email_otp_verification/presentation/email_otp_verification_screen.dart`
- `test/features/identity/email_otp_verification/email_otp_verification_golden_test.dart`

Render command used on `2026-07-27`:

```powershell
flutter test test/features/identity/email_otp_verification/email_otp_verification_golden_test.dart --update-goldens --dart-define=AP_GOLDEN_REVIEW=true --dart-define=AP_GOLDEN_MATERIAL_ICONS_PATH=D:/DevTools/ActivePlaybook/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf
```

The F-005 batch uses the same pinned font and icon checksums recorded above.
The `01:48` countdown is a deterministic layout fixture; runtime availability
is derived from the server challenge expiry. Human approval remains required
before any baseline promotion.

## F-006 Account recovery

Status: `PENDING_HUMAN_REVIEW`

The 40 `F-006__*__v1.png` files are deterministic implementation-review
candidates for 10 applicable states at `360x800`, `390x844`, `430x932` and
`1024x1366`. They are rendered directly from `AccountRecoveryView`; they do
not replace the reference inputs in `design/screens/identity-household/F-006`
and are not an approved visual regression baseline.

Source:

- `lib/features/identity/account_recovery/presentation/account_recovery_screen.dart`
- `test/features/identity/account_recovery/account_recovery_golden_test.dart`

Render command used on `2026-07-27`:

```powershell
flutter test test/features/identity/account_recovery/account_recovery_golden_test.dart --update-goldens --dart-define=AP_GOLDEN_REVIEW=true --dart-define=AP_GOLDEN_MATERIAL_ICONS_PATH=D:/DevTools/ActivePlaybook/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf
```

The F-006 batch uses the same pinned font and icon checksums recorded above.
The tablet implementation intentionally keeps one continuous viewport
background under `ADR-014`; only its content rail is constrained. Human
approval remains required before any baseline promotion.

## F-007 Data transparency primer

Status: `PENDING_HUMAN_REVIEW`

The 44 `F-007__*__v1.png` files are deterministic implementation-review
candidates for 11 applicable states at `360x800`, `390x844`, `430x932` and
`1024x1366`. They are rendered directly from `DataTransparencyView`. The
existing static files in `design/screens/identity-household/F-007` remain
design references and are not rewritten by this harness.

Source:

- `lib/features/household/data_transparency/presentation/data_transparency_screen.dart`
- `test/features/household/data_transparency/data_transparency_golden_test.dart`

Render command used on `2026-07-27`:

```powershell
flutter test test/features/household/data_transparency/data_transparency_golden_test.dart --update-goldens --dart-define=AP_GOLDEN_REVIEW=true --dart-define=AP_GOLDEN_MATERIAL_ICONS_PATH=D:/DevTools/ActivePlaybook/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf
```

The batch uses the registered Be Vietnam Pro and Material Icons binaries.
Production routing, detailed choices and any write remain fail-closed while
`OD-043` is open. Human approval remains required before baseline promotion.

## F-008 Household creation

Status: `PENDING_HUMAN_REVIEW`

The 40 `F-008__*__v1.png` files are deterministic implementation-review
candidates for 10 applicable states at `360x800`, `390x844`, `430x932` and
`1024x1366`. They are rendered directly from `HouseholdCreationView`. The
existing static F-008 image remains a historical direction reference and is
not rewritten by this harness.

Source:

- `lib/features/household/household_creation/presentation/household_creation_screen.dart`
- `test/features/household/household_creation/household_creation_golden_test.dart`

Render command used on `2026-07-27`:

```powershell
flutter test test/features/household/household_creation/household_creation_golden_test.dart --update-goldens --dart-define=AP_GOLDEN_REVIEW=true --dart-define=AP_GOLDEN_MATERIAL_ICONS_PATH=D:/DevTools/ActivePlaybook/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf
```

The batch uses the registered Be Vietnam Pro and Material Icons binaries.
Production routing and the authenticated Core API adapter remain fail-closed.
Human approval remains required before baseline promotion.

## F-053 Recent authentication

Status: `PENDING_HUMAN_REVIEW`

The 48 `F-053__*__v1.png` files are deterministic implementation-review
candidates for 12 applicable states at `360x800`, `390x844`, `430x932` and
`1024x1366`. They are rendered directly from `RecentAuthenticationView`; no
independent design image existed for F-053 and no synthetic image was used as
implementation evidence.

Source:

- `lib/features/identity/recent_authentication/presentation/recent_authentication_screen.dart`
- `test/features/identity/recent_authentication/recent_authentication_golden_test.dart`

Render command used on `2026-07-27`:

```powershell
flutter test test/features/identity/recent_authentication/recent_authentication_golden_test.dart --update-goldens --dart-define=AP_GOLDEN_REVIEW=true --dart-define=AP_GOLDEN_MATERIAL_ICONS_PATH=D:/DevTools/ActivePlaybook/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf
```

The batch uses the registered Be Vietnam Pro and Material Icons binaries.
Production remains fail-closed without the separately reviewed Core API and
platform adapters. Human approval remains required before baseline promotion.

## F-038 Family invitation

Status: `PENDING_HUMAN_REVIEW`

The 44 `F-038__*__v1.png` files are deterministic implementation-review
candidates for 11 applicable states at `360x800`, `390x844`, `430x932` and
`1024x1366`. They are rendered directly from `FamilyInvitationView`; the 44
existing BA files in `design/screens/identity-household/F-038` remain design
references and are not rewritten by this harness.

Source:

- `lib/features/household/family_invitation/presentation/family_invitation_screen.dart`
- `test/features/household/family_invitation/family_invitation_golden_test.dart`

Render command used on `2026-07-28`:

```powershell
flutter test test/features/household/family_invitation/family_invitation_golden_test.dart --update-goldens --dart-define=AP_GOLDEN_REVIEW=true --dart-define=AP_GOLDEN_MATERIAL_ICONS_PATH=D:/DevTools/ActivePlaybook/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf
```

The batch uses the registered Be Vietnam Pro and Material Icons binaries.
Production navigation remains fail closed until F-037 entry/projection and
delivery behavior are approved. Core API success means the invitation record
was created; it does not claim delivery. Human approval remains required before
baseline promotion.

## F-037 Family member directory

Status: `PENDING_HUMAN_REVIEW`

The 48 `F-037__*__v1.png` files are deterministic implementation-review
candidates for 12 applicable states at `360x800`, `390x844`, `430x932` and
`1024x1366`. They are rendered from the full `ApTrustIdentityShell` viewport
using `FamilyMemberDirectoryView`; the existing 48 BA files under
`design/screens/identity-household/F-037` remain static design references.

Source:

- `lib/features/household/family_member_directory/presentation/family_member_directory_screen.dart`
- `test/features/household/family_member_directory/family_member_directory_golden_test.dart`

Render command used on `2026-07-28`:

```powershell
flutter test test/features/household/family_member_directory/family_member_directory_golden_test.dart --update-goldens --dart-define=AP_GOLDEN_REVIEW=true --dart-define=AP_GOLDEN_MATERIAL_ICONS_PATH=D:/DevTools/ActivePlaybook/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf
```

The batch uses the registered Be Vietnam Pro and Material Icons binaries.
Production remains fail closed because OpenAPI 1.1 lacks the combined pending
invitation and user-facing member-name projection. Human approval remains
required before baseline promotion.

## F-040 Caregiver child-profile access

Status: `PENDING_HUMAN_REVIEW`

The 52 `F-040__*__v1.png` files are deterministic implementation-review
candidates for 13 applicable states at `360x800`, `390x844`, `430x932` and
`1024x1366`. They are rendered from the full `ApTrustIdentityShell` viewport
using `CaregiverChildAccessView`; the existing 52 BA files under
`design/screens/identity-household/F-040` remain unchanged design references.

Source:

- `lib/features/household/caregiver_child_access/presentation/caregiver_child_access_screen.dart`
- `test/features/household/caregiver_child_access/caregiver_child_access_golden_test.dart`

Render command used on `2026-07-28`:

```powershell
flutter test test/features/household/caregiver_child_access/caregiver_child_access_golden_test.dart --update-goldens --dart-define=AP_GOLDEN_REVIEW=true --dart-define=AP_GOLDEN_MATERIAL_ICONS_PATH=D:/DevTools/ActivePlaybook/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf
```

The batch uses the registered Be Vietnam Pro and Material Icons binaries. A
separate non-update comparison run passed all 52 candidates. Production
navigation remains fail closed because OpenAPI 1.1 lacks the authorized
collection projection needed to show every active child profile that may be
selected. The released membership PATCH adapter is implemented. Human
approval remains required before baseline promotion.
