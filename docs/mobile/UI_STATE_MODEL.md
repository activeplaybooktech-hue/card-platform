# UI State Model

`ApScreenState<T>` remains owned by `ap_foundation`. Operation, action, refresh
and pagination have separate focused models. Features must not combine
independent loading, error, empty and offline booleans. User-facing copy remains
in localization catalogues, not foundation packages.
