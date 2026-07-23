import 'package:ap_foundation/ap_foundation.dart';
import 'package:test/test.dart';

void main() {
  test('a failed result retains its correlation identifier', () {
    const ApCorrelationId correlationId = ApCorrelationId(
      'synthetic-correlation',
    );
    const ApResult<String> result = ApFailed<String>(
      ApFailure(
        code: ApErrorCode.offline,
        message: 'Synthetic offline fixture',
        retryable: true,
        correlationId: correlationId,
      ),
    );

    expect((result as ApFailed<String>).failure.correlationId, correlationId);
  });

  test('screen state variants are mutually exclusive', () {
    const ApScreenState<String> state = ApScreenOfflineWithCache<String>(
      'synthetic-cache',
    );

    expect(state, isA<ApScreenOfflineWithCache<String>>());
    expect(state, isNot(isA<ApScreenLoading<String>>()));
    expect(state, isNot(isA<ApScreenEmpty<String>>()));
  });

  test('action failure retains structured failure', () {
    const ApActionState state = ApActionFailed(
      ApFailure(code: ApErrorCode.timeout, message: 'synthetic'),
    );

    expect((state as ApActionFailed).failure.code, ApErrorCode.timeout);
  });
}
