# Feature Flags and Updates

Flags are typed and use fail-safe defaults. Scanner and pack download are
disabled when values are missing or malformed. Kill switches do not authorize
new behavior. Semantic versions are parsed numerically and resolve to none,
soft update, required update or security block. No remote provider is connected.
