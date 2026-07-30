import 'dart:convert';

import 'package:ap_foundation/ap_foundation.dart';

import 'src/http_transport.dart';
import 'src/platform_http_transport_stub.dart'
    if (dart.library.io) 'src/platform_http_transport_io.dart'
    if (dart.library.html) 'src/platform_http_transport_web.dart'
    as platform;

export 'src/http_transport.dart'
    show
        ApRawHttpRequest,
        ApRawHttpResponse,
        ApRawHttpTransport,
        ApTransportException,
        ApTransportFailureKind;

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

final class ApNoAuthInterceptor implements ApAuthInterceptor {
  const ApNoAuthInterceptor();

  @override
  Future<ApApiRequest> intercept(ApApiRequest request) async => request;
}

/// Opaque bearer credential supplied by the authenticated-session boundary.
///
/// The credential is deliberately redacted from its string representation so
/// request diagnostics cannot expose it accidentally.
final class ApBearerToken {
  const ApBearerToken(this.value)
    : assert(value.length > 0, 'A bearer token cannot be empty.');

  final String value;

  @override
  String toString() => '[REDACTED]';
}

abstract interface class ApBearerTokenProvider {
  Future<ApBearerToken?> currentToken();
}

/// Process-memory session boundary. No credential is written to preferences,
/// logs or application files; a process restart deliberately requires sign-in.
final class EphemeralApBearerTokenProvider implements ApBearerTokenProvider {
  ApBearerToken? _token;

  void replace(ApBearerToken token) {
    _token = token;
  }

  void clear() {
    _token = null;
  }

  @override
  Future<ApBearerToken?> currentToken() async => _token;
}

final class UnavailableApBearerTokenProvider implements ApBearerTokenProvider {
  const UnavailableApBearerTokenProvider();

  @override
  Future<ApBearerToken?> currentToken() async => null;
}

final class ApAuthenticationUnavailable implements Exception {
  const ApAuthenticationUnavailable();
}

final class ApBearerAuthInterceptor implements ApAuthInterceptor {
  const ApBearerAuthInterceptor(this.tokenProvider);

  final ApBearerTokenProvider tokenProvider;

  @override
  Future<ApApiRequest> intercept(ApApiRequest request) async {
    final ApBearerToken? token = await tokenProvider.currentToken();
    if (token == null) {
      throw const ApAuthenticationUnavailable();
    }
    return request.copyWith(
      headers: <String, String>{
        ...request.headers,
        'authorization': 'Bearer ${token.value}',
      },
    );
  }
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

/// JSON Core API client for mobile/desktop runtimes.
///
/// Authentication, command metadata and the raw HTTP transport remain
/// separate seams. The client never logs request headers or bodies.
final class ApJsonApiClient implements ApApiClient {
  ApJsonApiClient({
    required Uri baseUrl,
    required ApAuthInterceptor authInterceptor,
    ApRawHttpTransport? transport,
    this.correlationInterceptor = const ApCorrelationInterceptor(),
  }) : _baseUrl = _normalizedBaseUrl(baseUrl),
       _authInterceptor = authInterceptor,
       _transport = transport ?? createApPlatformHttpTransport();

  final Uri _baseUrl;
  final ApAuthInterceptor _authInterceptor;
  final ApRawHttpTransport _transport;
  final ApCorrelationInterceptor correlationInterceptor;

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async {
    try {
      final ApApiRequest withCommandHeaders = correlationInterceptor.intercept(
        request,
      );
      final ApApiRequest authenticated = await _authInterceptor.intercept(
        withCommandHeaders,
      );
      final String? encodedBody = authenticated.body == null
          ? null
          : jsonEncode(authenticated.body);
      final ApRawHttpResponse response = await _transport.send(
        ApRawHttpRequest(
          method: _methodName(authenticated.method),
          uri: _resolveRequestUri(_baseUrl, authenticated.path),
          headers: <String, String>{
            'accept': 'application/json',
            if (encodedBody != null) 'content-type': 'application/json',
            ...authenticated.headers,
          },
          body: encodedBody,
        ),
      );
      final Object? decodedBody = response.body.trim().isEmpty
          ? null
          : jsonDecode(response.body);
      return ApSuccess<ApApiResponse<T>>(
        ApApiResponse<T>(
          statusCode: response.statusCode,
          body: decodedBody as T,
        ),
      );
    } on ApAuthenticationUnavailable {
      return ApFailed<ApApiResponse<T>>(
        ApFailure(
          code: ApErrorCode.authorization,
          message: 'authenticated-session-unavailable',
          retryable: false,
          correlationId: request.correlationId,
        ),
      );
    } on ApTransportException catch (error) {
      return ApFailed<ApApiResponse<T>>(
        ApFailure(
          code: switch (error.kind) {
            ApTransportFailureKind.offline => ApErrorCode.offline,
            ApTransportFailureKind.timeout => ApErrorCode.timeout,
            ApTransportFailureKind.unavailable => ApErrorCode.unavailable,
          },
          message: 'core-api-transport-failed',
          retryable: error.kind != ApTransportFailureKind.unavailable,
          correlationId: request.correlationId,
        ),
      );
    } on FormatException {
      return ApFailed<ApApiResponse<T>>(
        ApFailure(
          code: ApErrorCode.unknown,
          message: 'core-api-response-invalid',
          retryable: true,
          correlationId: request.correlationId,
        ),
      );
    } on Object {
      return ApFailed<ApApiResponse<T>>(
        ApFailure(
          code: ApErrorCode.unknown,
          message: 'core-api-request-failed',
          retryable: false,
          correlationId: request.correlationId,
        ),
      );
    }
  }
}

ApRawHttpTransport createApPlatformHttpTransport() =>
    platform.createApPlatformHttpTransport();

Uri _normalizedBaseUrl(Uri value) {
  if (!value.hasScheme || value.host.isEmpty) {
    throw ArgumentError.value(value, 'baseUrl', 'Must be an absolute URL.');
  }
  return value.replace(
    path: value.path.endsWith('/') ? value.path : '${value.path}/',
    query: null,
    fragment: null,
  );
}

Uri _resolveRequestUri(Uri baseUrl, String requestPath) {
  final Uri relative = Uri.parse(requestPath);
  if (relative.hasScheme ||
      relative.hasAuthority ||
      relative.pathSegments.contains('..')) {
    throw ArgumentError.value(
      requestPath,
      'request.path',
      'Must be a relative Core API path.',
    );
  }
  final String normalizedPath = relative.path.replaceFirst(RegExp(r'^/+'), '');
  return baseUrl.resolveUri(
    relative.replace(path: normalizedPath, fragment: null),
  );
}

String _methodName(ApHttpMethod method) => switch (method) {
  ApHttpMethod.get => 'GET',
  ApHttpMethod.post => 'POST',
  ApHttpMethod.put => 'PUT',
  ApHttpMethod.patch => 'PATCH',
  ApHttpMethod.delete => 'DELETE',
};
