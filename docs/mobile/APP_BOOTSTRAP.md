# App Bootstrap

The single `AppBootstrapCoordinator` models cold start, initialization,
required update, consent, unauthenticated, authenticated, degraded-offline and
fatal outcomes. It initializes small local foundations first. Scanner, media,
motion renderer, full sync and preload remain lazy and cannot block the first
usable frame.
