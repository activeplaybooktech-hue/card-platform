import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:test/test.dart';

void main() {
  ApRuntimeConfig configFor(
    ApEnvironment environment,
    ApFlavor flavor, {
    required bool allowMockProviders,
  }) {
    return ApRuntimeConfig(
      environment: environment,
      flavor: flavor,
      endpoint: ApEndpointConfig(apiBaseUrl: Uri.https('example.invalid')),
      buildInfo: const ApBuildInfo(
        version: '1.0.0',
        buildNumber: '1',
        commit: 'abcdef0',
      ),
      featureFlagNamespace: flavor.name,
      observabilityEnvironment: flavor.name,
      allowMockProviders: allowMockProviders,
      minimumVersionSource: 'test',
    );
  }

  test('production rejects mock providers', () {
    final ApRuntimeConfig config = configFor(
      ApEnvironment.prod,
      ApFlavor.prod,
      allowMockProviders: true,
    );
    expect(
      () => const ApRuntimeConfigValidator().validate(config),
      throwsA(isA<RuntimeConfigException>()),
    );
  });

  test('staging rejects mock providers', () {
    final ApRuntimeConfig config = configFor(
      ApEnvironment.staging,
      ApFlavor.staging,
      allowMockProviders: true,
    );
    expect(
      () => const ApRuntimeConfigValidator().validate(config),
      throwsA(isA<RuntimeConfigException>()),
    );
  });

  test('compile-time staging configuration disables mock providers', () async {
    final ApRuntimeConfig config = await const ApCompileTimeConfigLoader(
      ApFlavor.staging,
    ).load();
    expect(config.allowMockProviders, isFalse);
  });

  test('staging permits HTTP only for an explicit loopback configuration', () {
    final ApRuntimeConfig config = ApRuntimeConfig(
      environment: ApEnvironment.staging,
      flavor: ApFlavor.staging,
      endpoint: ApEndpointConfig(
        apiBaseUrl: Uri.parse('http://127.0.0.1:3001'),
      ),
      buildInfo: const ApBuildInfo(
        version: '0.0.0-local-real',
        buildNumber: '1',
        commit: '0000000',
      ),
      featureFlagNamespace: 'staging',
      observabilityEnvironment: 'staging',
      allowMockProviders: false,
      minimumVersionSource: 'test',
      allowLoopbackHttp: true,
    );

    expect(
      () => const ApRuntimeConfigValidator().validate(config),
      returnsNormally,
    );
  });

  test('staging rejects non-loopback HTTP even when local HTTP is enabled', () {
    final ApRuntimeConfig config = ApRuntimeConfig(
      environment: ApEnvironment.staging,
      flavor: ApFlavor.staging,
      endpoint: ApEndpointConfig(
        apiBaseUrl: Uri.parse('http://api.staging.example.test'),
      ),
      buildInfo: const ApBuildInfo(
        version: '0.0.0-local-real',
        buildNumber: '1',
        commit: '0000000',
      ),
      featureFlagNamespace: 'staging',
      observabilityEnvironment: 'staging',
      allowMockProviders: false,
      minimumVersionSource: 'test',
      allowLoopbackHttp: true,
    );

    expect(
      () => const ApRuntimeConfigValidator().validate(config),
      throwsA(isA<RuntimeConfigException>()),
    );
  });

  test('public configuration rejects secret-like keys', () {
    expect(
      () => const ApRuntimeConfigValidator().rejectSensitivePublicValues(
        <String, Object?>{'accessToken': 'x'},
      ),
      throwsA(isA<RuntimeConfigException>()),
    );
  });
}
