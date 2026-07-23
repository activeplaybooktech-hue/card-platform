# Mobile Font Asset Required

Status: `BLOCKED_ASSET_SUPPLY`

The canonical family is `Be Vietnam Pro Variable`, but the repository contains no approved mobile TTF/OTF binary. Flutter therefore keeps `fontFamily` unset and uses the platform system font, as approved for the CODEX-000 foundation.

Do not download a font at runtime or add an unreviewed binary.

To replace the fallback, the owner must provide or authorize acquisition from an official source and approve one of:

1. A variable TTF whose Android/iOS shaping, Vietnamese glyph coverage, and Flutter weight mapping have been verified.
2. Static TTF files for weights 400, 500, 600, and 700.

Before integration, record the source URL, publisher, license file, exact filenames, SHA-256 checksums, repository-use boundary, and human typography review.
