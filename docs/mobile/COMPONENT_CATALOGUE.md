# Mobile Component Catalogue

| Family | Components | Owner |
|---|---|---|
| Foundations | `ApText`, `ApLogo`, `ApIcon`, `ApSurface`, `ApDivider` | `ap_design_system` |
| Actions | `ApPrimaryButton`, `ApSecondaryButton`, `ApTertiaryButton`, `ApDestructiveButton`, `ApIconButton`, `ApBackButton`, `ApCloseButton`, `ApScanButton`, `ApActionButton` | `ap_design_system` |
| Inputs | `ApTextField`, `ApOtpField`, `ApSearchField`, `ApSelectField`, `ApCheckbox`, `ApSwitch`, `ApRadioGroup`, `ApFormSection`, `ApInlineFieldError` | `ap_design_system` |
| Feedback | `ApInlineMessage`, `ApTrustNotice`, `ApPrivacyNotice`, `ApStatusBanner`, `ApOfflineBanner`, `ApSnackbar`, `ApProgressBar`, `ApSkeletonBlock`, `ApCircularProgress` | `ap_design_system` |
| Layout | `ApAdaptiveLayout`, `ApWindowWidthClass`, `ApPageScaffold`, `ApResponsiveContainer`, `ApSafeScrollView`, `ApSection`, `ApCard`, `ApBottomActionArea`, `ApDialog`, `ApBottomSheet` | `ap_design_system` |
| States | `ApStateView`, loading/empty/error/offline/permission/signed-out/read-only panels, `ApParentGate` | `ap_design_system` |
| Headers | Brand, Parent, Play, Scan Overlay, Modal, Trust Center, `ApParentHomeHeader`, `ApTrustSettingsHeader` | `ap_design_system` |
| Shells | Parent, Play, Scan, Onboarding, Modal, `ApParentHomeShell` | `ap_design_system` |
| Trust launch | `ApTrustLaunchShell`, `ApTrustLaunchHeader`, `ApTrustLaunchCopy`, `ApTrustStatusCard`, `ApTrustLaunchActions`, `ApTrustLaunchFootnote` | `ap_design_system` |
| Trust identity | `ApTrustIdentityShell`, `ApTrustIdentityHeader`, `ApTrustVerificationHeader`, `ApTrustRecoveryHeader`, `ApTrustDataHeader`, `ApTrustHouseholdHeader`, `ApTrustIdentityCopy`, `ApTrustIdentityFormSurface` | `ap_design_system` |
| Motion | visibility/state/page transitions, transform, asset, signature shells, handoff | `ap_motion` |

A catalogue entry is not approval to add business copy. Components accept localized copy from callers.

`ApPrimaryButton.minimumHeight` may raise the canonical 48 logical-pixel touch
target when an approved Screen Requirement calls for a taller CTA; the
component asserts that callers cannot reduce the shared minimum.

`ApOtpField.length` is optional when the released provider contract does not
define a fixed code length. `showLabelAbove` supports the Trust form pattern
while preserving the semantic text-field label and one-time-code autofill hint.

`ApTrustHouseholdHeader` reuses the canonical Trust mark/header primitive for
Household setup. `ApTrustIdentityFormSurface.padding` may be supplied only when
an approved Screen Requirement calls for denser internal rhythm; its default is
unchanged and interactive controls must still satisfy the shared touch-target
minimum.

`ApAdaptiveLayout` owns canonical window classes and responsive outer padding.
Shells paint the full viewport; content components may use
`ApLayoutTokens.readableMaxWidth`, `trustContentMaxWidth` or `contentMaxWidth`
without turning the whole screen into a centered phone surface.

`ApTrustRecoveryHeader` owns the approved horizontal lockup plus back/help
actions. At large text on compact widths, actions and lockup reflow into
separate rows; callers must not position the lockup with viewport-specific
offsets.

`ApTrustDataHeader` gives data-use and consent explanations an explicit
Trust Layer entry point while reusing the horizontal-lockup layout primitive.
It does not own product copy, consent categories, defaults or write behavior.

`ApTrustVerificationHeader` applies the same adaptive rule to the canonical
mark used by verification screens. At text scale 170% or greater on compact
widths, back/help actions occupy their own row and the mark moves below them;
the screen owns no fixed header coordinates.

`ApTrustSettingsHeader` is the explicit Trust Layer entry point for adult
application preferences. It reuses the adaptive canonical mark geometry but
owns no product copy, persistence scope, notification permission or analytics
behavior.

`ApParentHomeShell` owns the continuous warm-to-horizon viewport background
and adaptive content rail for the authenticated Parent root. Its paired
`ApParentHomeHeader` renders only the supplied horizontal lockup and Help
action; Parent Home feature data and actions remain outside the design system.

`ApSwitch.description` provides business-copy-free helper placement through
the shared Material semantics instead of forcing each feature to rebuild a
switch row.

`ApTextField.showCounter` lets an approved requirement suppress Material's
default counter while retaining an enforced maximum length. `ApSelectField`
supports disabled, helper, hint and inline-error states without changing its
native menu semantics. `ApRadioGroup` supports nullable required selection,
helper/error copy, adaptive columns and optional descriptions; multi-column
labels scale within their tile while the original localized text remains the
semantic label. Large text and narrow layouts must switch to one column rather
than clip a choice.

F-009 and F-039 reuse `ApTrustIdentityShell`,
`ApTrustHouseholdHeader`, `ApStateView`, `ApStateTransition` and the shared
action family. Their invite summary, member access orbit, role option,
child-scope summary, comparison and revoke-impact surfaces remain
feature-owned because they encode Household domain meaning. Compact variants
may reduce visual padding and type size to the approved design, but interactive
rows retain at least 48 logical pixels and 200% text remains reachable through
natural vertical scrolling.
