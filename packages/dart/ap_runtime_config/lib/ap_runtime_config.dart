enum ApEnvironment { dev, staging, prod }

enum ApFlavor { dev, staging, prod }

final class ApBuildInfo {
  const ApBuildInfo({
    required this.version,
    required this.buildNumber,
    required this.commit,
  });

  final String version;
  final String buildNumber;
  final String commit;
}

final class ApEndpointConfig {
  const ApEndpointConfig({required this.apiBaseUrl});

  final Uri apiBaseUrl;
}

final class ApPublicKeyConfig {
  const ApPublicKeyConfig({this.configVerificationKey});

  final String? configVerificationKey;
}

final class ApRuntimeConfig {
  const ApRuntimeConfig({
    required this.environment,
    required this.flavor,
    required this.endpoint,
    required this.buildInfo,
    required this.featureFlagNamespace,
    required this.observabilityEnvironment,
    required this.allowMockProviders,
    required this.minimumVersionSource,
    this.allowLoopbackHttp = false,
    this.publicKeys = const ApPublicKeyConfig(),
  });

  final ApEnvironment environment;
  final ApFlavor flavor;
  final ApEndpointConfig endpoint;
  final ApBuildInfo buildInfo;
  final String featureFlagNamespace;
  final String observabilityEnvironment;
  final bool allowMockProviders;
  final String minimumVersionSource;
  final bool allowLoopbackHttp;
  final ApPublicKeyConfig publicKeys;
}

final class ApConfigFailure {
  const ApConfigFailure(this.message);
  final String message;
}

final class RuntimeConfigException implements Exception {
  const RuntimeConfigException(this.failure);
  final ApConfigFailure failure;
}

abstract interface class ApRuntimeConfigLoader {
  Future<ApRuntimeConfig> load();
}

final class ApCompileTimeConfigLoader implements ApRuntimeConfigLoader {
  const ApCompileTimeConfigLoader(
    this.flavor, {
    this.allowLoopbackHttp = false,
  });

  final ApFlavor flavor;
  final bool allowLoopbackHttp;

  @override
  Future<ApRuntimeConfig> load() async {
    final ApEnvironment environment = ApEnvironment.values.byName(flavor.name);
    final String baseUrl = switch (flavor) {
      ApFlavor.dev => const String.fromEnvironment(
        'AP_API_BASE_URL',
        defaultValue: 'https://dev.invalid',
      ),
      ApFlavor.staging => const String.fromEnvironment(
        'AP_API_BASE_URL',
        defaultValue: 'https://staging.invalid',
      ),
      ApFlavor.prod => const String.fromEnvironment(
        'AP_API_BASE_URL',
        defaultValue: 'https://production.invalid',
      ),
    };
    return ApRuntimeConfig(
      environment: environment,
      flavor: flavor,
      endpoint: ApEndpointConfig(apiBaseUrl: Uri.parse(baseUrl)),
      buildInfo: const ApBuildInfo(
        version: String.fromEnvironment(
          'AP_APP_VERSION',
          defaultValue: '0.0.0',
        ),
        buildNumber: String.fromEnvironment(
          'AP_BUILD_NUMBER',
          defaultValue: '0',
        ),
        commit: String.fromEnvironment('AP_COMMIT', defaultValue: 'unknown'),
      ),
      featureFlagNamespace: 'active-playbook.${flavor.name}',
      observabilityEnvironment: flavor.name,
      allowMockProviders: flavor == ApFlavor.dev,
      minimumVersionSource: 'bundled-safe-default',
      allowLoopbackHttp: allowLoopbackHttp,
    );
  }
}

final class ApRuntimeConfigValidator {
  const ApRuntimeConfigValidator();

  static final RegExp _sensitiveKey = RegExp(
    r'token|secret|password|private.?key|activation',
    caseSensitive: false,
  );

  void validate(ApRuntimeConfig config) {
    final Uri endpoint = config.endpoint.apiBaseUrl;
    final bool isHttps = endpoint.hasScheme && endpoint.scheme == 'https';
    final bool isAllowedLoopbackHttp =
        config.environment == ApEnvironment.staging &&
        config.allowLoopbackHttp &&
        endpoint.scheme == 'http' &&
        <String>{'localhost', '127.0.0.1', '::1'}.contains(endpoint.host);
    if (!isHttps && !isAllowedLoopbackHttp) {
      throw const RuntimeConfigException(
        ApConfigFailure(
          'API base URL must use HTTPS, except for an explicit staging loopback.',
        ),
      );
    }
    if (config.environment != ApEnvironment.dev && config.allowMockProviders) {
      throw const RuntimeConfigException(
        ApConfigFailure('Staging and production cannot allow mock providers.'),
      );
    }
  }

  void rejectSensitivePublicValues(Map<String, Object?> values) {
    for (final String key in values.keys) {
      if (_sensitiveKey.hasMatch(key)) {
        throw RuntimeConfigException(
          ApConfigFailure('Public configuration contains forbidden key: $key'),
        );
      }
    }
  }
}
