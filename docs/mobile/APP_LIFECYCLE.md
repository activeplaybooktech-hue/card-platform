# App Lifecycle

The lifecycle coordinator forwards platform state to policy observers.
Background transitions preserve the session, pause applicable playback/motion
and may obscure sensitive surfaces. Foreground handling revalidates only
necessary state; it does not restart bootstrap or refresh every service.
