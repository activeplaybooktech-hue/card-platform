import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_dynamic_player/ap_dynamic_player.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) =>
          const FoundationHome(),
    ),
    GoRoute(
      path: '/parent-shell',
      builder: (BuildContext context, GoRouterState state) =>
          const ParentModeShell(),
    ),
    GoRoute(
      path: '/child-shell',
      builder: (BuildContext context, GoRouterState state) =>
          const ChildPlayShell(),
    ),
    GoRoute(
      path: '/mock-login',
      builder: (BuildContext context, GoRouterState state) =>
          const MockLoginShell(),
    ),
    if (kDebugMode) ...<RouteBase>[
      GoRoute(
        path: '/dev/components',
        builder: (BuildContext context, GoRouterState state) =>
            const ComponentGallery(),
      ),
      GoRoute(
        path: '/dev/motion',
        builder: (BuildContext context, GoRouterState state) =>
            const MotionLab(),
      ),
    ],
  ],
  errorBuilder: (BuildContext context, GoRouterState state) => const ApScaffold(
    title: 'Không tìm thấy',
    body: ApBlockingError(message: 'Route không có trong shell cục bộ.'),
  ),
);

final class FamilyMobileApp extends StatelessWidget {
  const FamilyMobileApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    routerConfig: _router,
    theme: ApTheme.light(),
    title: 'Family mobile local shell',
  );
}

final class FoundationHome extends StatelessWidget {
  const FoundationHome({super.key});

  @override
  Widget build(BuildContext context) => ApScaffold(
    title: 'Family app foundation',
    body: ListView(
      children: <Widget>[
        const ApTrustNotice(
          message:
              'SYNTHETIC_NON_PRODUCTION — không có auth, camera hoặc API production.',
        ),
        const SizedBox(height: ApSpacing.groupSmall),
        ApPrimaryButton(
          label: 'Parent Mode shell',
          onPressed: () => context.go('/parent-shell'),
        ),
        const SizedBox(height: ApSpacing.ctaGap),
        ApSecondaryButton(
          label: 'Child Play shell',
          onPressed: () => context.go('/child-shell'),
        ),
        const SizedBox(height: ApSpacing.ctaGap),
        ApSecondaryButton(
          label: 'Mock login',
          onPressed: () => context.go('/mock-login'),
        ),
        if (kDebugMode) ...<Widget>[
          const SizedBox(height: ApSpacing.groupSmall),
          const Divider(),
          ApSecondaryButton(
            label: 'Development component gallery',
            onPressed: () => context.go('/dev/components'),
          ),
          const SizedBox(height: ApSpacing.ctaGap),
          ApSecondaryButton(
            label: 'Development Motion Lab',
            onPressed: () => context.go('/dev/motion'),
          ),
        ],
      ],
    ),
  );
}

final class ParentModeShell extends StatelessWidget {
  const ParentModeShell({super.key});

  @override
  Widget build(BuildContext context) => ApScaffold(
    title: 'Parent Mode shell',
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const ApTrustNotice(
          message:
              'Trust Layer placeholder. Không đọc hoặc ghi dữ liệu gia đình.',
        ),
        const SizedBox(height: ApSpacing.groupSmall),
        ApSecondaryButton(label: 'Quay lại', onPressed: () => context.go('/')),
      ],
    ),
  );
}

final class ChildPlayShell extends StatefulWidget {
  const ChildPlayShell({super.key});

  @override
  State<ChildPlayShell> createState() => _ChildPlayShellState();
}

final class _ChildPlayShellState extends State<ChildPlayShell> {
  final FoundationDynamicPlayer _player = FoundationDynamicPlayer();
  bool _handoffRequired = false;

  Future<void> _playSyntheticMoment() async {
    await _player.prepare();
    await _player.play();
    await _player.complete();
    if (mounted) {
      setState(() => _handoffRequired = true);
    }
  }

  @override
  Widget build(BuildContext context) => ApScaffold(
    title: 'Child Play shell',
    body: Center(
      child: _handoffRequired
          ? ApParentGate(
              message:
                  'Khoảnh khắc minh hoạ đã kết thúc. Màn hình dừng tự nhiên đang hoạt động.',
              onContinue: () => context.go('/'),
            )
          : ApPrimaryButton(
              label: 'Bắt đầu khoảnh khắc minh hoạ',
              onPressed: _playSyntheticMoment,
            ),
    ),
  );
}

final class MockLoginShell extends StatelessWidget {
  const MockLoginShell({super.key});

  @override
  Widget build(BuildContext context) => ApScaffold(
    title: 'Mock login placeholder',
    body: ListView(
      children: <Widget>[
        const ApTrustNotice(
          message: 'Form không gửi dữ liệu và không xác thực tài khoản.',
        ),
        const SizedBox(height: ApSpacing.groupSmall),
        const ApTextField(label: 'Email minh hoạ', enabled: false),
        const SizedBox(height: ApSpacing.ctaGap),
        const ApPrimaryButton(label: 'Đăng nhập bị vô hiệu hoá'),
      ],
    ),
  );
}

final class ComponentGallery extends StatelessWidget {
  const ComponentGallery({super.key});

  @override
  Widget build(BuildContext context) => const ApScaffold(
    title: 'Component gallery — development only',
    body: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ApPrimaryButton(label: 'Default'),
          SizedBox(height: ApSpacing.ctaGap),
          ApPrimaryButton(label: 'Loading', loading: true),
          SizedBox(height: ApSpacing.ctaGap),
          ApSecondaryButton(label: 'Secondary'),
          SizedBox(height: ApSpacing.ctaGap),
          ApTextField(label: 'Error', errorText: 'Synthetic validation error'),
          SizedBox(height: ApSpacing.groupSmall),
          ApTrustNotice(
            message: 'Synthetic fixture; no account or production data.',
          ),
          SizedBox(height: ApSpacing.groupSmall),
          ApAsyncView(loading: true, child: Text('Synthetic async success')),
          SizedBox(height: ApSpacing.groupSmall),
          ApAsyncView(
            loading: false,
            error: 'Synthetic async error',
            child: Text('Synthetic async success'),
          ),
          SizedBox(height: ApSpacing.groupSmall),
          ApEmptyState(title: 'Empty', message: 'Synthetic empty state'),
          SizedBox(height: ApSpacing.groupSmall),
          ApRecoverableError(message: 'Synthetic recoverable error'),
          SizedBox(height: ApSpacing.groupSmall),
          ApBlockingError(message: 'Synthetic blocking error'),
          SizedBox(height: ApSpacing.groupSmall),
          ApOfflineState(message: 'Synthetic offline state'),
          SizedBox(height: ApSpacing.groupSmall),
          ApPermissionState(message: 'Synthetic permission state'),
          SizedBox(height: ApSpacing.groupSmall),
          ApDialog(
            title: 'Dialog fixture',
            description: 'Inline component preview; no command is submitted.',
            actions: <Widget>[ApPrimaryButton(label: 'Disabled action')],
          ),
          SizedBox(height: ApSpacing.groupSmall),
          ApBottomSheet(
            title: 'Bottom sheet fixture',
            child: Text('Inline component preview'),
          ),
          SizedBox(height: ApSpacing.groupSmall),
          ApParentGate(
            message: 'Synthetic parent handoff state.',
            onContinue: null,
          ),
        ],
      ),
    ),
  );
}

final class MotionLab extends StatelessWidget {
  const MotionLab({super.key});

  static const List<ApMotionPurpose> purposes = <ApMotionPurpose>[
    ApMotionPurpose.press,
    ApMotionPurpose.componentTransition,
    ApMotionPurpose.pageTransition,
    ApMotionPurpose.cardPortal,
    ApMotionPurpose.objectAlive,
    ApMotionPurpose.journeyConstellation,
  ];

  @override
  Widget build(BuildContext context) {
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    return ApScaffold(
      title: 'Motion Lab — development only',
      body: ListView.separated(
        itemCount: purposes.length + 2,
        separatorBuilder: (BuildContext context, int index) => const Divider(),
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            return ListTile(
              title: const Text('Reduce Motion'),
              trailing: Text(reducedMotion ? 'Bật' : 'Tắt'),
            );
          }
          if (index == 1) {
            return ListTile(
              title: const Text('Large Text'),
              trailing: Text(
                MediaQuery.textScalerOf(context).scale(1) > 1 ? 'Bật' : 'Tắt',
              ),
            );
          }
          final ApMotionPurpose purpose = purposes[index - 2];
          return ListTile(
            title: Text(purpose.name),
            subtitle: const Text('Native placeholder • autoplay false'),
          );
        },
      ),
    );
  }
}
