# Mobile UI Rules

1. Use Calm Wonder: Trust Layer for adult/security surfaces and Wonder Layer for Child Play.
2. Search the component catalogue before creating a widget.
3. Use semantic localization keys for all visible and accessibility copy.
4. Use canonical tokens through `ap_design_system`.
5. Use `ApScreenState<T>` and `ApStateView<T>`.
6. Use explicit header/shell variants.
7. Keep one primary action in Child Play and provide a natural stop.
8. Do not expose commerce, pressure mechanics, ranking, shame, or infinite feeds in Child Play.
9. Test semantics, large text, reduced motion, error, offline, and permission behavior.
10. Keep human visual approval `PENDING` until a real reviewer records approval.
11. Classify layout from current window/parent constraints: compact `<600`,
    medium `600–839`, expanded `840–1199`, large `>=1200` logical pixels.
12. Use `MediaQuery.sizeOf` for the app window, `LayoutBuilder` for local space,
    and `SafeArea` for display intrusions; never branch on device model or
    orientation.
13. Paint the intended page background across the whole viewport. Constrain
    only content rails, readable copy, forms, status cards and actions.
14. Use `ApAdaptiveLayout` for responsive padding/max-width. A fixed phone
    canvas, clipped copy, accidental side gutter or header magic coordinate is
    a blocking defect.
15. Test resizing and breakpoint edges `599/600`, `839/840`, tablet portrait,
    short-height wide windows and text scales `1.0/1.3/2.0`.
