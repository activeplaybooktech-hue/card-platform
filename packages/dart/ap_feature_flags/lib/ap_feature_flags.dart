final class FeatureFlagKey<T> {
  const FeatureFlagKey(this.name, this.safeDefault);
  final String name;
  final T safeDefault;
}

final class FeatureFlagSnapshot {
  const FeatureFlagSnapshot(this.values);
  final Map<String, Object?> values;
}

abstract interface class FeatureFlagSource {
  Future<FeatureFlagSnapshot> loadCached();
}

final class FeatureFlagEvaluator {
  const FeatureFlagEvaluator(this.snapshot);
  final FeatureFlagSnapshot snapshot;

  T value<T>(FeatureFlagKey<T> key) {
    final Object? candidate = snapshot.values[key.name];
    return candidate is T ? candidate : key.safeDefault;
  }
}

abstract final class FeatureFlagSafeDefaults {
  static const FeatureFlagKey<bool> disableScanner = FeatureFlagKey<bool>(
    'disableScanner',
    true,
  );
  static const FeatureFlagKey<bool> disablePackDownload = FeatureFlagKey<bool>(
    'disablePackDownload',
    true,
  );
  static const FeatureFlagKey<List<String>> disableSpecificPack =
      FeatureFlagKey<List<String>>('disableSpecificPack', <String>[]);
  static const FeatureFlagKey<List<String>> disableSpecificEpisode =
      FeatureFlagKey<List<String>>('disableSpecificEpisode', <String>[]);
  static const FeatureFlagKey<bool> forceParentMode = FeatureFlagKey<bool>(
    'forceParentMode',
    false,
  );
}

enum AppUpdatePolicy { none, softUpdate, requiredUpdate, securityBlock }

final class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, this.minor, this.patch);

  factory AppVersion.parse(String value) {
    final List<String> parts = value.split('+').first.split('.');
    if (parts.length != 3) throw FormatException('Invalid semantic version.');
    return AppVersion(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  final int major;
  final int minor;
  final int patch;

  @override
  int compareTo(AppVersion other) {
    for (final (int left, int right) in <(int, int)>[
      (major, other.major),
      (minor, other.minor),
      (patch, other.patch),
    ]) {
      if (left != right) return left.compareTo(right);
    }
    return 0;
  }
}

final class VersionConstraint {
  const VersionConstraint({required this.minimum, required this.policy});
  final AppVersion minimum;
  final AppUpdatePolicy policy;
}

final class MinimumVersionDecision {
  const MinimumVersionDecision(this.policy);
  final AppUpdatePolicy policy;

  static MinimumVersionDecision evaluate(
    AppVersion current,
    VersionConstraint constraint,
  ) => MinimumVersionDecision(
    current.compareTo(constraint.minimum) < 0
        ? constraint.policy
        : AppUpdatePolicy.none,
  );
}
