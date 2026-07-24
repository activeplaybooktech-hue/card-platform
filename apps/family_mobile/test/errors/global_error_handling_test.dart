import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/app/errors/global_error_handling.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps timeouts to a retryable semantic failure', () {
    final ApFailure failure = const ApFailureMapper().map(
      TimeoutException('synthetic'),
    );
    expect(failure.code, ApErrorCode.timeout);
    expect(failure.retryable, isTrue);
    expect(failure.message, 'operation_failed');
  });
}
