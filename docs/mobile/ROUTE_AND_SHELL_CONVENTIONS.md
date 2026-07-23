# Route and Shell Conventions

- Define names in `ApRouteNames` and paths in `ApRoutePaths`.
- Build the router in application composition, not inside a feature widget.
- Apply `ApRouteGuards` at the router boundary; backend authorization remains authoritative.
- Use `ParentShellRoute` and `PlayShellRoute` for plane separation.
- Use named `context.goNamed`/`pushNamed` calls.
- Do not deep-link Child Play to commerce or security surfaces.
- Development routes are included only when the router is constructed with the debug-only flag.
- Use Navigator only for an approved local dialog or nested flow.
