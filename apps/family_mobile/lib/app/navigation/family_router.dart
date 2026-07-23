import 'package:family_mobile/app/screens/foundation_screens.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

abstract final class ApRouteNames {
  static const String home = 'home';
  static const String parent = 'parent';
  static const String play = 'play';
  static const String parentGate = 'parent-gate';
  static const String error = 'error';
  static const String components = 'components';
  static const String states = 'states';
  static const String typography = 'typography';
  static const String motion = 'motion';
}

abstract final class ApRoutePaths {
  static const String home = '/';
  static const String parent = '/parent';
  static const String play = '/play';
  static const String parentGate = '/parent-gate';
  static const String error = '/error';
  static const String components = '/dev/components';
  static const String states = '/dev/states';
  static const String typography = '/dev/typography';
  static const String motion = '/dev/motion';
}

abstract interface class ApRouteGuards {
  String? redirect(GoRouterState state);
}

final class AllowFoundationRouteGuards implements ApRouteGuards {
  const AllowFoundationRouteGuards();

  @override
  String? redirect(GoRouterState state) => null;
}

abstract final class ParentShellRoute {
  static RouteBase build() => GoRoute(
    name: ApRouteNames.parent,
    path: ApRoutePaths.parent,
    builder: (BuildContext context, GoRouterState state) =>
        const ParentFoundationScreen(),
  );
}

abstract final class PlayShellRoute {
  static RouteBase build() => GoRoute(
    name: ApRouteNames.play,
    path: ApRoutePaths.play,
    builder: (BuildContext context, GoRouterState state) =>
        const ChildPlayFoundationScreen(),
  );
}

GoRouter createFamilyRouter({
  required ApRouteGuards guards,
  required bool includeDevelopmentRoutes,
}) => GoRouter(
  initialLocation: ApRoutePaths.home,
  redirect: (BuildContext context, GoRouterState state) =>
      guards.redirect(state),
  routes: <RouteBase>[
    GoRoute(
      name: ApRouteNames.home,
      path: ApRoutePaths.home,
      builder: (BuildContext context, GoRouterState state) =>
          FoundationHome(showDevelopmentLinks: includeDevelopmentRoutes),
    ),
    ParentShellRoute.build(),
    PlayShellRoute.build(),
    GoRoute(
      name: ApRouteNames.parentGate,
      path: ApRoutePaths.parentGate,
      builder: (BuildContext context, GoRouterState state) =>
          const ParentGateFoundationScreen(),
    ),
    GoRoute(
      name: ApRouteNames.error,
      path: ApRoutePaths.error,
      builder: (BuildContext context, GoRouterState state) =>
          const FoundationErrorScreen(),
    ),
    if (includeDevelopmentRoutes) ...<RouteBase>[
      GoRoute(
        name: ApRouteNames.components,
        path: ApRoutePaths.components,
        builder: (BuildContext context, GoRouterState state) =>
            const ComponentGalleryScreen(),
      ),
      GoRoute(
        name: ApRouteNames.states,
        path: ApRoutePaths.states,
        builder: (BuildContext context, GoRouterState state) =>
            const StateGalleryScreen(),
      ),
      GoRoute(
        name: ApRouteNames.typography,
        path: ApRoutePaths.typography,
        builder: (BuildContext context, GoRouterState state) =>
            const TypographyGalleryScreen(),
      ),
      GoRoute(
        name: ApRouteNames.motion,
        path: ApRoutePaths.motion,
        builder: (BuildContext context, GoRouterState state) =>
            const MotionGalleryScreen(),
      ),
    ],
  ],
  errorBuilder: (BuildContext context, GoRouterState state) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return FoundationErrorScreen(
      title: copy.notFoundTitle,
      message: copy.notFoundMessage,
    );
  },
);
