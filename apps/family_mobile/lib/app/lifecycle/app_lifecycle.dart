import 'package:flutter/widgets.dart';

enum SensitiveScreenProtectionPolicy { none, obscureWhenBackgrounded }

enum PlaybackLifecyclePolicy { pauseWhenInactive }

enum BackgroundTransitionPolicy { preserveSession }

abstract interface class AppLifecycleStateObserver {
  void onLifecycleStateChanged(AppLifecycleState state);
}

final class AppLifecycleCoordinator with WidgetsBindingObserver {
  AppLifecycleCoordinator(this.observers);
  final List<AppLifecycleStateObserver> observers;

  void start() => WidgetsBinding.instance.addObserver(this);
  void stop() => WidgetsBinding.instance.removeObserver(this);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    for (final AppLifecycleStateObserver observer in observers) {
      observer.onLifecycleStateChanged(state);
    }
  }
}
