import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/app/navigation/family_router.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final class FamilyMobileApp extends StatefulWidget {
  const FamilyMobileApp({
    this.includeDevelopmentRoutes = kDebugMode,
    super.key,
  });

  final bool includeDevelopmentRoutes;

  @override
  State<FamilyMobileApp> createState() => _FamilyMobileAppState();
}

final class _FamilyMobileAppState extends State<FamilyMobileApp> {
  late final GoRouter _router = createFamilyRouter(
    guards: const AllowFoundationRouteGuards(),
    includeDevelopmentRoutes: widget.includeDevelopmentRoutes,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    routerConfig: _router,
    theme: ApTheme.light(),
    onGenerateTitle: (BuildContext context) =>
        AppLocalizations.of(context).appTitle,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
  );
}
