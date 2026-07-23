import 'package:ap_foundation/ap_foundation.dart';

enum ApMotionPurpose {
  press,
  loading,
  componentTransition,
  pageTransition,
  cardPortal,
  objectAlive,
  journeyConstellation,
  screenHandoff,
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
    this.maxLoopCount = 1,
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
  final int maxLoopCount;
  final bool decorative;
  final String? reducedMotionFallbackId;
  final MotionAssetManifest? asset;

  ApMotionSpec copyWith({
    String? id,
    Duration? duration,
    bool? autoplay,
    bool? loop,
    int? maxLoopCount,
  }) => ApMotionSpec(
    id: id ?? this.id,
    purpose: purpose,
    renderer: renderer,
    duration: duration ?? this.duration,
    autoplay: autoplay ?? this.autoplay,
    loop: loop ?? this.loop,
    maxLoopCount: maxLoopCount ?? this.maxLoopCount,
    decorative: decorative,
    reducedMotionFallbackId: reducedMotionFallbackId,
    asset: asset,
  );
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
      return _failure('Motion autoplay is prohibited.');
    }
    if (spec.maxLoopCount < 0 || spec.maxLoopCount > 1) {
      return _failure('Motion loop count must be between zero and one.');
    }
    if (spec.loop && spec.purpose != ApMotionPurpose.loading) {
      return _failure('Only a bounded loading indicator may loop.');
    }
    if (spec.loop && spec.maxLoopCount != 1) {
      return _failure('A loading loop must stop after one loop.');
    }
    if (spec.decorative && spec.loop) {
      return _failure('Decorative motion cannot loop.');
    }
    if (_isSignature(spec.purpose) && spec.reducedMotionFallbackId == null) {
      return _failure('Signature motion requires a reduced-motion fallback.');
    }
    return ApSuccess<ApMotionSpec>(spec);
  }

  ApFailed<ApMotionSpec> _failure(String message) => ApFailed<ApMotionSpec>(
    ApFailure(code: ApErrorCode.validation, message: message),
  );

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

  ApMotionSpec resolve(ApMotionSpec spec) {
    if (!reduceMotion) {
      return spec;
    }
    return spec.copyWith(
      id: spec.reducedMotionFallbackId ?? spec.id,
      duration: Duration.zero,
      autoplay: false,
      loop: false,
      maxLoopCount: 0,
    );
  }

  String resolveAssetId(ApMotionSpec spec) => resolve(spec).id;
}

abstract interface class ApMotionPlayer {
  bool get isPlaying;
  Future<void> play(ApMotionSpec spec);
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
}

abstract interface class ApMotionBackend {
  Future<void> play(ApMotionSpec spec);
  Future<void> pause();
  Future<void> resume();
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

class NativeMotionPlayer implements ApMotionPlayer {
  NativeMotionPlayer({
    this.reduceMotion = false,
    ApMotionPolicy policy = const ApMotionPolicy(),
  }) : _policy = policy;

  final bool reduceMotion;
  final ApMotionPolicy _policy;
  bool _isPlaying = false;
  bool _isPaused = false;
  ApMotionSpec? lastResolvedSpec;

  @override
  bool get isPlaying => _isPlaying && !_isPaused;

  @override
  Future<void> play(ApMotionSpec spec) async {
    _validate(spec);
    lastResolvedSpec = ReducedMotionResolver(
      reduceMotion: reduceMotion,
    ).resolve(spec);
    _isPlaying = lastResolvedSpec!.duration > Duration.zero;
    _isPaused = false;
  }

  @override
  Future<void> pause() async {
    if (_isPlaying) {
      _isPaused = true;
    }
  }

  @override
  Future<void> resume() async {
    if (_isPlaying) {
      _isPaused = false;
    }
  }

  @override
  Future<void> stop() async {
    _isPlaying = false;
    _isPaused = false;
  }

  void _validate(ApMotionSpec spec) {
    final ApResult<ApMotionSpec> validation = _policy.validate(spec);
    if (validation is ApFailed<ApMotionSpec>) {
      throw StateError(validation.failure.message);
    }
  }
}

class _BackendMotionPlayer implements ApMotionPlayer {
  _BackendMotionPlayer({
    required this.backend,
    this.reduceMotion = false,
    ApMotionPolicy policy = const ApMotionPolicy(),
  }) : _policy = policy;

  final ApMotionBackend backend;
  final bool reduceMotion;
  final ApMotionPolicy _policy;
  bool _isPlaying = false;

  @override
  bool get isPlaying => _isPlaying;

  @override
  Future<void> play(ApMotionSpec spec) async {
    final ApResult<ApMotionSpec> validation = _policy.validate(spec);
    if (validation is ApFailed<ApMotionSpec>) {
      throw StateError(validation.failure.message);
    }
    final ApMotionSpec resolved = ReducedMotionResolver(
      reduceMotion: reduceMotion,
    ).resolve(spec);
    if (resolved.duration == Duration.zero) {
      await backend.stop();
      _isPlaying = false;
      return;
    }
    await backend.play(resolved);
    _isPlaying = true;
  }

  @override
  Future<void> pause() async {
    await backend.pause();
    _isPlaying = false;
  }

  @override
  Future<void> resume() async {
    await backend.resume();
    _isPlaying = true;
  }

  @override
  Future<void> stop() async {
    await backend.stop();
    _isPlaying = false;
  }
}

final class LottieMotionPlayer extends _BackendMotionPlayer {
  LottieMotionPlayer({
    required super.backend,
    super.reduceMotion,
    super.policy,
  });
}

final class MockRiveMotionPlayer extends _BackendMotionPlayer {
  MockRiveMotionPlayer({
    required super.backend,
    super.reduceMotion,
    super.policy,
  });
}

final class NoOpMotionPlayer implements ApMotionPlayer {
  const NoOpMotionPlayer();

  @override
  bool get isPlaying => false;

  @override
  Future<void> pause() async {}

  @override
  Future<void> play(ApMotionSpec spec) async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> stop() async {}
}

final class MockMotionPlayer implements ApMotionPlayer {
  final List<ApMotionSpec> played = <ApMotionSpec>[];
  bool paused = false;

  @override
  bool get isPlaying => played.isNotEmpty && !paused;

  @override
  Future<void> play(ApMotionSpec spec) async {
    final ApResult<ApMotionSpec> validation = const ApMotionPolicy().validate(
      spec,
    );
    if (validation is ApFailed<ApMotionSpec>) {
      throw StateError(validation.failure.message);
    }
    played.add(spec);
    paused = false;
  }

  @override
  Future<void> pause() async {
    paused = true;
  }

  @override
  Future<void> resume() async {
    if (played.isNotEmpty) {
      paused = false;
    }
  }

  @override
  Future<void> stop() async {
    played.clear();
    paused = false;
  }
}

final class MotionRouter {
  const MotionRouter({
    required this.nativePlayer,
    this.lottiePlayer,
    this.videoPlayer,
    this.rivePlayer,
  });

  final ApMotionPlayer nativePlayer;
  final ApMotionPlayer? lottiePlayer;
  final ApMotionPlayer? videoPlayer;
  final ApMotionPlayer? rivePlayer;

  ApMotionPlayer resolve(ApMotionRenderer renderer) => switch (renderer) {
    ApMotionRenderer.native => nativePlayer,
    ApMotionRenderer.lottie =>
      lottiePlayer ?? _unsupported(ApMotionRenderer.lottie),
    ApMotionRenderer.video =>
      videoPlayer ?? _unsupported(ApMotionRenderer.video),
    ApMotionRenderer.rive => rivePlayer ?? _unsupported(ApMotionRenderer.rive),
  };

  Never _unsupported(ApMotionRenderer renderer) => throw UnsupportedError(
    '${renderer.name} renderer adapter is not installed.',
  );
}
