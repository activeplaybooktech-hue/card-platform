import 'package:ap_foundation/ap_foundation.dart';

enum ApMotionPurpose {
  press,
  loading,
  componentTransition,
  pageTransition,
  cardPortal,
  objectAlive,
  journeyConstellation,
}

enum ApMotionRenderer { native, lottie, rive, video }

final class ApMotionSpec {
  const ApMotionSpec({
    required this.id,
    required this.purpose,
    required this.renderer,
    required this.duration,
    this.autoplay = false,
    this.loop = false,
    this.decorative = false,
    this.reducedMotionFallbackId,
    this.asset,
  });

  final String id;
  final ApMotionPurpose purpose;
  final ApMotionRenderer renderer;
  final Duration duration;
  final bool autoplay;
  final bool loop;
  final bool decorative;
  final String? reducedMotionFallbackId;
  final MotionAssetManifest? asset;
}

final class MotionAssetManifest {
  const MotionAssetManifest({
    required this.immutableUri,
    required this.version,
    required this.checksumSha256,
  });

  final Uri immutableUri;
  final String version;
  final String checksumSha256;
}

final class ApMotionPolicy {
  const ApMotionPolicy();

  ApResult<ApMotionSpec> validate(ApMotionSpec spec) {
    if (spec.autoplay) {
      return const ApFailed<ApMotionSpec>(
        ApFailure(
          code: ApErrorCode.validation,
          message: 'Motion autoplay is prohibited by default.',
        ),
      );
    }
    if (spec.decorative && spec.loop) {
      return const ApFailed<ApMotionSpec>(
        ApFailure(
          code: ApErrorCode.validation,
          message: 'Decorative infinite motion is prohibited.',
        ),
      );
    }
    if (_isSignature(spec.purpose) && spec.reducedMotionFallbackId == null) {
      return const ApFailed<ApMotionSpec>(
        ApFailure(
          code: ApErrorCode.validation,
          message: 'Signature motion requires a reduced-motion fallback.',
        ),
      );
    }
    return ApSuccess<ApMotionSpec>(spec);
  }

  bool _isSignature(ApMotionPurpose purpose) => switch (purpose) {
    ApMotionPurpose.cardPortal ||
    ApMotionPurpose.objectAlive ||
    ApMotionPurpose.journeyConstellation => true,
    _ => false,
  };
}

final class ReducedMotionResolver {
  const ReducedMotionResolver({required this.reduceMotion});

  final bool reduceMotion;

  String resolveAssetId(ApMotionSpec spec) {
    if (!reduceMotion) {
      return spec.id;
    }
    return spec.reducedMotionFallbackId ?? spec.id;
  }
}

abstract interface class ApMotionPlayer {
  bool get isPlaying;
  Future<void> play(ApMotionSpec spec);
  Future<void> stop();
}

abstract interface class MotionTelemetry {
  void recordStarted(
    ApMotionSpec spec, {
    required ApCorrelationId correlationId,
  });
  void recordStopped(
    ApMotionSpec spec, {
    required ApCorrelationId correlationId,
  });
}

final class NativeMotionPlayer implements ApMotionPlayer {
  bool _isPlaying = false;

  @override
  bool get isPlaying => _isPlaying;

  @override
  Future<void> play(ApMotionSpec spec) async {
    final ApResult<ApMotionSpec> validation = const ApMotionPolicy().validate(
      spec,
    );
    if (validation is ApFailed<ApMotionSpec>) {
      throw StateError(validation.failure.message);
    }
    _isPlaying = true;
  }

  @override
  Future<void> stop() async {
    _isPlaying = false;
  }
}

final class MockMotionPlayer implements ApMotionPlayer {
  final List<ApMotionSpec> played = <ApMotionSpec>[];

  @override
  bool get isPlaying => played.isNotEmpty;

  @override
  Future<void> play(ApMotionSpec spec) async {
    played.add(spec);
  }

  @override
  Future<void> stop() async {
    played.clear();
  }
}

final class MotionRouter {
  const MotionRouter({required this.nativePlayer});

  final ApMotionPlayer nativePlayer;

  ApMotionPlayer resolve(ApMotionRenderer renderer) => switch (renderer) {
    ApMotionRenderer.native => nativePlayer,
    ApMotionRenderer.lottie ||
    ApMotionRenderer.rive ||
    ApMotionRenderer.video => throw UnsupportedError(
      'Renderer adapter is not installed in CODEX-000.',
    ),
  };
}
