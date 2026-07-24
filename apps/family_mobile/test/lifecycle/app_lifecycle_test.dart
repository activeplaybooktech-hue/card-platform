import 'package:family_mobile/app/lifecycle/app_lifecycle.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('forwards lifecycle state without resetting session', () {
    final _Observer observer = _Observer();
    AppLifecycleCoordinator(<AppLifecycleStateObserver>[
      observer,
    ]).didChangeAppLifecycleState(AppLifecycleState.paused);
    expect(observer.last, AppLifecycleState.paused);
  });
}

final class _Observer implements AppLifecycleStateObserver {
  AppLifecycleState? last;
  @override
  void onLifecycleStateChanged(AppLifecycleState state) => last = state;
}
