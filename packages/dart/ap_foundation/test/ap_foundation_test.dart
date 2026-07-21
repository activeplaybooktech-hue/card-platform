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
}
