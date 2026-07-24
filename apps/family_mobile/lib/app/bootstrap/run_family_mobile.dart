import 'dart:async';

import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/app.dart';
import 'package:family_mobile/app/bootstrap/app_bootstrap.dart';
import 'package:family_mobile/app/bootstrap/foundation_bootstrap_services.dart';
import 'package:family_mobile/app/errors/global_error_handling.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> runFamilyMobile(ApFlavor flavor) async {
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      final ApErrorReporter reporter = kDebugMode
          ? const ConsoleErrorReporter()
          : const NoOpErrorReporter();
      ApUncaughtErrorHandler(reporter).install();
      final AppBootstrapSnapshot snapshot = await AppBootstrapCoordinator(
        configLoader: ApCompileTimeConfigLoader(flavor),
        services: const FoundationBootstrapServices(),
      ).initialize();
      if (snapshot.state == AppBootstrapState.fatalError) {
        await reporter.report(snapshot.failure!, StackTrace.current);
      }
      runApp(const ProviderScope(child: FamilyMobileApp()));
    },
    (Object error, StackTrace stack) async {
      final ApErrorReporter reporter = kDebugMode
          ? const ConsoleErrorReporter()
          : const NoOpErrorReporter();
      await reporter.report(error, stack);
    },
  );
}
