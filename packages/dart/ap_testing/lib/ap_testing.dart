import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:ap_networking/ap_networking.dart';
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
    this.logicalSize = const Size(390, 844),
    this.largeText = false,
    this.reducedMotion = false,
    super.key,
  });

  final Widget child;
  final Size logicalSize;
  final bool largeText;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQueryData(
      size: logicalSize,
      devicePixelRatio: 1,
      disableAnimations: reducedMotion,
      textScaler: TextScaler.linear(largeText ? 1.3 : 1),
    ),
    child: child,
  );
}

MockMotionPlayer fakeMotionPlayer() => MockMotionPlayer();
