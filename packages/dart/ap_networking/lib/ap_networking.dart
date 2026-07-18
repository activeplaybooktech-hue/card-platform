import 'package:ap_foundation/ap_foundation.dart';

enum ApHttpMethod { get, post, put, patch, delete }

final class ApApiRequest {
  const ApApiRequest({
    required this.method,
    required this.path,
    required this.correlationId,
    this.idempotencyKey,
    this.body,
    this.headers = const <String, String>{},
  });

  final ApHttpMethod method;
  final String path;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey? idempotencyKey;
  final Object? body;
  final Map<String, String> headers;

  ApApiRequest copyWith({Map<String, String>? headers}) => ApApiRequest(
    method: method,
    path: path,
    correlationId: correlationId,
    idempotencyKey: idempotencyKey,
    body: body,
    headers: headers ?? this.headers,
  );
}

final class ApApiResponse<T> {
  const ApApiResponse({required this.statusCode, required this.body});

  final int statusCode;
  final T body;
}

abstract interface class ApApiClient {
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request);
}

abstract interface class ApAuthInterceptor {
  Future<ApApiRequest> intercept(ApApiRequest request);
}

final class ApCorrelationInterceptor {
  const ApCorrelationInterceptor();

  ApApiRequest intercept(ApApiRequest request) => request.copyWith(
    headers: <String, String>{
      ...request.headers,
      'x-correlation-id': request.correlationId.value,
      if (request.idempotencyKey case final ApIdempotencyKey key)
        'idempotency-key': key.value,
    },
  );
}

abstract interface class ApNetworkFailureMapper {
  ApFailure map(Object error, {required ApCorrelationId correlationId});
}

abstract interface class ApRetryPolicy {
  bool shouldRetry({required ApFailure failure, required int attempt});
}
