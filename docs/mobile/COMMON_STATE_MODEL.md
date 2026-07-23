# Common State Model

`ApScreenState<T>` is a sealed presentation model with mutually exclusive variants:

- initial
- loading
- content
- empty
- offline with cache
- offline without cache
- recoverable error
- blocking error
- permission required
- permission denied
- sign-in expired
- read-only

`ApStateView<T>` exhaustively maps the model to shared UI. Feature presentation models must not replace it with independent `isLoading`, `isError`, `isOffline`, or `isEmpty` booleans.

`ApActionState` models idle, running, succeeded, and failed command UI separately from screen state.
