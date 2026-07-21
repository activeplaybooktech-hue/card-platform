import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:test/test.dart';

void main() {
  test('correlation interceptor adds command headers', () {
    const ApApiRequest request = ApApiRequest(
      method: ApHttpMethod.post,
      path: '/synthetic-command',
      correlationId: ApCorrelationId('corr-1'),
      idempotencyKey: ApIdempotencyKey('idem-1'),
    );
    final ApApiRequest intercepted = const ApCorrelationInterceptor().intercept(
      request,
    );

    expect(intercepted.headers['x-correlation-id'], 'corr-1');
    expect(intercepted.headers['idempotency-key'], 'idem-1');
  });
}
