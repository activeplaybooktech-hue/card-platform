# Mobile UI Duplication Policy

Before adding UI:

1. Search the component catalogue and package exports.
2. Reuse common state panels and `ApStateView`.
3. Reuse the explicit header and shell for the plane.
4. Keep domain-specific UI in the feature if only one feature owns its behavior.
5. Promote a component only when its API is stable, business-copy-free, tokenized, localized by the caller, and tested.

Prohibited duplication includes feature-local loading/error/offline panels, another logo renderer, another generic header, direct route strings, copied token values, and wrapper widgets that only rename an existing shared component.
