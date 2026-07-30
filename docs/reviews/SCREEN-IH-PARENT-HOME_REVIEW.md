# SCREEN-IH-PARENT-HOME — Review record

## Review scope

- Direction: Editorial Family Hub.
- Layer: Parent Trust.
- Source of implementation truth:
  `apps/family_mobile/lib/features/household/parent_home/`.
- Deterministic fixture only; no production data.
- Viewports: `390×844`, `430×932`, `1024×1366`, `1440×900`.
- Accessibility variants: `REDUCED_MOTION`, `LARGE_TEXT`.

## Human direction decision

The Product Owner rejected the earlier dashboard direction, reviewed the
Editorial Family Hub renders and replied `ok triển khai màn code` on
`2026-07-29`. This is evidence that the direction may be implemented; it is not
recorded as approval of the later Flutter pixels.

Approved direction files:

- `design/screens/identity-household/SCREEN-IH-PARENT-HOME/_direction-review/SCREEN-IH-PARENT-HOME__DEFAULT__390x844__direction-editorial-v1.png`
- `design/screens/identity-household/SCREEN-IH-PARENT-HOME/_direction-review/SCREEN-IH-PARENT-HOME__DEFAULT__430x932__direction-editorial-v1.png`
- `design/screens/identity-household/SCREEN-IH-PARENT-HOME/_direction-review/SCREEN-IH-PARENT-HOME__DEFAULT__1024x1366__direction-editorial-v1.png`
- `design/screens/identity-household/SCREEN-IH-PARENT-HOME/_direction-review/SCREEN-IH-PARENT-HOME__DEFAULT__1440x900__direction-editorial-v1.png`

## Automated implementation evidence

- 44 Flutter golden candidates rendered from the production widget.
- Widget checks pass from 320 to 1200 logical pixels, including `599/600` and
  `839/840`.
- Full-window background verified at `1024×1366`.
- 200% text, Reduced Motion and user-facing language gates pass.
- Permission-denied, expired-sign-in and blocking states hide Household and
  ChildProfile data.
- The Core API adapter fails closed for multiple Household memberships when no
  preferred Household is supplied.

## Pending human review

- Compare Flutter DEFAULT at 390, 1024 and 1440 against the approved direction.
- Test screen reader and switch/keyboard navigation on a real target.
- Approve or reject Flutter candidates before moving any PNG out of
  `goldens/pending`.
- Product Owner assigns a canonical `F-*` and approves the active-Household
  selection/persistence contract for accounts that belong to multiple
  Households.

Current final visual status: `PENDING_HUMAN_REVIEW`.
