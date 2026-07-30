import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/identity/authentication_methods/application/authentication_methods_controller.dart';
import 'package:family_mobile/features/identity/authentication_methods/domain/authentication_methods.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads the safe projection with a fresh correlation', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <AuthenticationMethodsLoadResult>[
        AuthenticationMethodsLoadSucceeded(_snapshot),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final AuthenticationMethodsController controller = container.read(
      authenticationMethodsControllerProvider.notifier,
    );

    controller.begin(const AuthenticationMethodsContext());
    final AuthenticationMethodsSnapshot? result = await controller.load();

    expect(result, same(_snapshot));
    expect(gateway.loadRequests.single.correlationId.value, 'correlation-1');
    expect(
      container.read(authenticationMethodsControllerProvider).screenState,
      isA<ApScreenContent<AuthenticationMethodsSnapshot>>(),
    );
  });

  test('opening and confirmation are side-effect-free', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <AuthenticationMethodsLoadResult>[
        AuthenticationMethodsLoadSucceeded(_snapshot),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final AuthenticationMethodsController controller = container.read(
      authenticationMethodsControllerProvider.notifier,
    );

    controller.begin(const AuthenticationMethodsContext());
    await controller.load();
    controller.reviewPasskeyAddition();

    expect(
      container.read(authenticationMethodsControllerProvider).step,
      AuthenticationMethodsStep.confirmation,
    );
    expect(gateway.addRequests, isEmpty);
    expect(await controller.confirmAddPasskey(), isNull);
    expect(gateway.addRequests, isEmpty);
  });

  test('valid F-053 intent is required before permission step', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <AuthenticationMethodsLoadResult>[
        AuthenticationMethodsLoadSucceeded(_snapshot),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final AuthenticationMethodsController controller = container.read(
      authenticationMethodsControllerProvider.notifier,
    );

    controller.begin(
      const AuthenticationMethodsContext(stepUpIntentId: _stepUpIntentId),
    );
    await controller.load();
    controller.reviewPasskeyAddition();
    controller.continueAfterRecentAuthentication();

    final AuthenticationMethodsModel model = container.read(
      authenticationMethodsControllerProvider,
    );
    expect(model.step, AuthenticationMethodsStep.permissionRequired);
    expect(
      model.screenState,
      isA<ApScreenPermissionRequired<AuthenticationMethodsSnapshot>>(),
    );
  });

  test(
    'resume from F-053 submits exact metadata and commits on success',
    () async {
      final _RecordingGateway gateway = _RecordingGateway(
        loadResults: <AuthenticationMethodsLoadResult>[
          AuthenticationMethodsLoadSucceeded(_snapshot),
        ],
        addResults: const <AddAuthenticationFactorResult>[
          AddAuthenticationFactorSucceeded(_receipt),
        ],
      );
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final AuthenticationMethodsController controller = container.read(
        authenticationMethodsControllerProvider.notifier,
      );

      controller.begin(
        const AuthenticationMethodsContext(
          stepUpIntentId: _stepUpIntentId,
          resumeEnrollment: true,
        ),
      );
      await controller.load();
      expect(
        container.read(authenticationMethodsControllerProvider).step,
        AuthenticationMethodsStep.permissionRequired,
      );

      final AuthenticationFactorChangeReceipt? result = await controller
          .confirmAddPasskey();

      expect(result, same(_receipt));
      final AddAuthenticationFactorRequest request = gateway.addRequests.single;
      expect(request.factorType, AuthenticationFactorType.passkey);
      expect(request.expectedAccountId, _accountId);
      expect(request.expectedVersion, 7);
      expect(request.stepUpIntentId, _stepUpIntentId);
      expect(request.correlationId.value, 'command-correlation-1');
      expect(request.idempotencyKey.value, 'mobile-command-1');
      final AuthenticationMethodsModel model = container.read(
        authenticationMethodsControllerProvider,
      );
      expect(model.step, AuthenticationMethodsStep.success);
      expect(model.receipt, same(_receipt));
    },
  );

  test('retry after uncertain failure reuses the exact command', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <AuthenticationMethodsLoadResult>[
        AuthenticationMethodsLoadSucceeded(_snapshot),
      ],
      addResults: const <AddAuthenticationFactorResult>[
        AddAuthenticationFactorFailed(
          reason: AuthenticationMethodsFailureReason.timeout,
          failure: ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic-timeout',
            retryable: true,
          ),
        ),
        AddAuthenticationFactorSucceeded(_receipt),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final AuthenticationMethodsController controller = container.read(
      authenticationMethodsControllerProvider.notifier,
    );

    controller.begin(
      const AuthenticationMethodsContext(
        stepUpIntentId: _stepUpIntentId,
        resumeEnrollment: true,
      ),
    );
    await controller.load();
    expect(await controller.confirmAddPasskey(), isNull);
    await controller.retry();

    expect(gateway.addRequests, hasLength(2));
    expect(
      gateway.addRequests[1].correlationId.value,
      gateway.addRequests[0].correlationId.value,
    );
    expect(
      gateway.addRequests[1].idempotencyKey.value,
      gateway.addRequests[0].idempotencyKey.value,
    );
    expect(
      container.read(authenticationMethodsControllerProvider).step,
      AuthenticationMethodsStep.success,
    );
  });

  test('stale version reloads instead of replaying the command', () async {
    final AuthenticationMethodsSnapshot refreshed =
        AuthenticationMethodsSnapshot(
          accountId: _accountId,
          accountVersion: 8,
          authorizationVersion: 5,
          status: AdultIdentityStatus.active,
          permission: FactorChangePermission.recentAuthenticationRequired,
          policyVersion: 'IH-SEC-1.0.0',
          updatedAtUtc: DateTime.utc(2026, 7, 28, 2, 45),
        );
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <AuthenticationMethodsLoadResult>[
        AuthenticationMethodsLoadSucceeded(_snapshot),
        AuthenticationMethodsLoadSucceeded(refreshed),
      ],
      addResults: const <AddAuthenticationFactorResult>[
        AddAuthenticationFactorFailed(
          reason: AuthenticationMethodsFailureReason.staleVersion,
          failure: ApFailure(
            code: ApErrorCode.conflict,
            message: 'STALE_RESOURCE_VERSION',
          ),
        ),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final AuthenticationMethodsController controller = container.read(
      authenticationMethodsControllerProvider.notifier,
    );

    controller.begin(
      const AuthenticationMethodsContext(
        stepUpIntentId: _stepUpIntentId,
        resumeEnrollment: true,
      ),
    );
    await controller.load();
    await controller.confirmAddPasskey();
    await controller.retry();

    expect(gateway.addRequests, hasLength(1));
    expect(gateway.loadRequests, hasLength(2));
    expect(
      container
          .read(authenticationMethodsControllerProvider)
          .lastKnown
          ?.accountVersion,
      8,
    );
  });

  test('telemetry excludes account, intent and command identifiers', () async {
    final _RecordingBreadcrumbs telemetry = _RecordingBreadcrumbs();
    final ProviderContainer container = _container(
      _RecordingGateway(
        loadResults: <AuthenticationMethodsLoadResult>[
          AuthenticationMethodsLoadSucceeded(_snapshot),
        ],
        addResults: const <AddAuthenticationFactorResult>[
          AddAuthenticationFactorSucceeded(_receipt),
        ],
      ),
      telemetry: telemetry,
    );
    addTearDown(container.dispose);
    final AuthenticationMethodsController controller = container.read(
      authenticationMethodsControllerProvider.notifier,
    );

    controller.begin(
      const AuthenticationMethodsContext(
        stepUpIntentId: _stepUpIntentId,
        resumeEnrollment: true,
      ),
    );
    await controller.load();
    await controller.confirmAddPasskey();

    final String evidence = telemetry.metadata.toString();
    expect(evidence, isNot(contains(_accountId)));
    expect(evidence, isNot(contains(_stepUpIntentId)));
    expect(evidence, isNot(contains('command-correlation-1')));
    expect(evidence, isNot(contains('mobile-command-1')));
  });
}

const String _accountId = '10000000-0000-4000-8000-000000000043';
const String _stepUpIntentId = '20000000-0000-4000-8000-000000000053';

final AuthenticationMethodsSnapshot _snapshot = AuthenticationMethodsSnapshot(
  accountId: _accountId,
  accountVersion: 7,
  authorizationVersion: 4,
  status: AdultIdentityStatus.active,
  permission: FactorChangePermission.recentAuthenticationRequired,
  policyVersion: 'IH-SEC-1.0.0',
  updatedAtUtc: DateTime.utc(2026, 7, 28, 2, 42),
);

const AuthenticationFactorChangeReceipt _receipt =
    AuthenticationFactorChangeReceipt(
      resourceId: _accountId,
      version: 8,
      authorizationVersion: 5,
      factorType: AuthenticationFactorType.passkey,
    );

ProviderContainer _container(
  AuthenticationMethodsGateway gateway, {
  BreadcrumbRecorder telemetry = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    authenticationMethodsGatewayProvider.overrideWithValue(gateway),
    authenticationMethodsCorrelationIdFactoryProvider.overrideWithValue(
      _FixedMetadataFactory(),
    ),
    authenticationMethodsCommandMetadataFactoryProvider.overrideWithValue(
      _FixedMetadataFactory(),
    ),
    authenticationMethodsTelemetryProvider.overrideWithValue(telemetry),
  ],
);

final class _FixedMetadataFactory
    implements HouseholdCommandMetadataFactory, HouseholdCorrelationIdFactory {
  var _correlationSequence = 0;
  var _commandSequence = 0;

  @override
  ApCorrelationId nextCorrelationId() {
    _correlationSequence += 1;
    return ApCorrelationId('correlation-$_correlationSequence');
  }

  @override
  HouseholdCommandMetadata next() {
    _commandSequence += 1;
    return HouseholdCommandMetadata(
      correlationId: ApCorrelationId('command-correlation-$_commandSequence'),
      idempotencyKey: ApIdempotencyKey('mobile-command-$_commandSequence'),
    );
  }
}

final class _RecordingGateway implements AuthenticationMethodsGateway {
  _RecordingGateway({
    this.loadResults = const <AuthenticationMethodsLoadResult>[],
    this.addResults = const <AddAuthenticationFactorResult>[],
  });

  final List<AuthenticationMethodsLoadResult> loadResults;
  final List<AddAuthenticationFactorResult> addResults;
  final List<AuthenticationMethodsLoadRequest> loadRequests =
      <AuthenticationMethodsLoadRequest>[];
  final List<AddAuthenticationFactorRequest> addRequests =
      <AddAuthenticationFactorRequest>[];
  var _loadIndex = 0;
  var _addIndex = 0;

  @override
  Future<AuthenticationMethodsLoadResult> load(
    AuthenticationMethodsLoadRequest request,
  ) async {
    loadRequests.add(request);
    return loadResults[_loadIndex++];
  }

  @override
  Future<AddAuthenticationFactorResult> addFactor(
    AddAuthenticationFactorRequest request,
  ) async {
    addRequests.add(request);
    return addResults[_addIndex++];
  }
}

final class _RecordingBreadcrumbs implements BreadcrumbRecorder {
  final List<Map<String, Object?>> metadata = <Map<String, Object?>>[];

  @override
  void record(String operation, Map<String, Object?> metadata) {
    this.metadata.add(<String, Object?>{'operation': operation, ...metadata});
  }
}
