# Global Error Handling

The application installs `runZonedGuarded`, `FlutterError.onError` and
`PlatformDispatcher.onError`. Development uses a privacy-safe console reporter;
the production shell uses a no-op reporter until a provider is approved.
Failure mapping returns semantic codes and never exposes raw exception copy to
the UI.
