import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:test/test.dart';

void main() {
  test('production rejects mock providers', () {
    final ApRuntimeConfig config = ApRuntimeConfig(
      environment: ApEnvironment.prod,
      flavor: ApFlavor.prod,
      endpoint: ApEndpointConfig(apiBaseUrl: Uri.https('example.invalid')),
      buildInfo: ApBuildInfo(version: '1.0.0', buildNumber: '1', commit: 'abc'),
      featureFlagNamespace: 'prod',
      observabilityEnvironment: 'prod',
      allowMockProviders: true,
      minimumVersionSource: 'test',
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
