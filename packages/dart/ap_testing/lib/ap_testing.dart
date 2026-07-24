import 'package:ap_feature_flags/ap_feature_flags.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:flutter/widgets.dart';

const String syntheticFixtureMarker = 'SYNTHETIC_NON_PRODUCTION';

final class FakeClock implements ApClock {
  const FakeClock(this.value);

  final DateTime value;

  @override
  DateTime nowUtc() => value.toUtc();
}

typedef FakeResponseBuilder = Object? Function(ApApiRequest request);

final class FakeApiClient implements ApApiClient {
  FakeApiClient(this.responseBuilder);

  final FakeResponseBuilder responseBuilder;
  final List<ApApiRequest> requests = <ApApiRequest>[];

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async {
    requests.add(request);
    return ApSuccess<ApApiResponse<T>>(
      ApApiResponse<T>(statusCode: 200, body: responseBuilder(request) as T),
    );
  }
}

final class FixtureFactory {
  const FixtureFactory();

  Map<String, Object?> record({required String id}) => <String, Object?>{
    'fixtureMarker': syntheticFixtureMarker,
    'id': id,
  };
}

final class ApGoldenHarness extends StatelessWidget {
  const ApGoldenHarness({
    required this.child,
    this.logicalSize = ApGoldenViewports.mobileMedium,
    this.textScale = 1,
    this.reducedMotion = false,
    super.key,
  });

  final Widget child;
  final Size logicalSize;
  final double textScale;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQueryData(
      size: logicalSize,
      devicePixelRatio: 1,
      disableAnimations: reducedMotion,
      textScaler: TextScaler.linear(textScale),
    ),
    child: child,
  );
}

MockMotionPlayer fakeMotionPlayer() => MockMotionPlayer();

abstract final class ApGoldenViewports {
  static const Size mobileSmall = Size(360, 800);
  static const Size mobileMedium = Size(390, 844);
  static const Size mobileLarge = Size(430, 932);
  static const Size tablet = Size(1024, 1366);

  static const List<Size> mobile = <Size>[
    mobileSmall,
    mobileMedium,
    mobileLarge,
  ];
}

abstract final class ApGoldenTextScales {
  static const double normal = 1;
  static const double large = 1.3;
  static const double accessibility = 2;

  static const List<double> all = <double>[normal, large, accessibility];
}

final class FakeFeatureFlagSource implements FeatureFlagSource {
  const FakeFeatureFlagSource(this.snapshot);
  final FeatureFlagSnapshot snapshot;

  @override
  Future<FeatureFlagSnapshot> loadCached() async => snapshot;
}

final class FakeRuntimeConfigLoader implements ApRuntimeConfigLoader {
  const FakeRuntimeConfigLoader(this.config);
  final ApRuntimeConfig config;

  @override
  Future<ApRuntimeConfig> load() async => config;
}

final class FakeTelemetry implements AppLogger {
  final List<AppLogRecord> records = <AppLogRecord>[];

  @override
  void log(AppLogRecord record) => records.add(record);
}

final class TestEnvironmentBuilder {
  TestEnvironmentBuilder({
    required this.config,
    this.flags = const FeatureFlagSnapshot(<String, Object?>{}),
  });

  final ApRuntimeConfig config;
  final FeatureFlagSnapshot flags;

  FakeRuntimeConfigLoader configLoader() => FakeRuntimeConfigLoader(config);
  FakeFeatureFlagSource flagSource() => FakeFeatureFlagSource(flags);
  FakeTelemetry telemetry() => FakeTelemetry();
}
