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

  test(
    'JSON client applies auth and command headers without leaking token',
    () async {
      final _RecordingTransport transport = _RecordingTransport(
        const ApRawHttpResponse(
          statusCode: 201,
          body: '{"family_id":"70000000-0000-4000-8000-000000000008"}',
        ),
      );
      final ApJsonApiClient client = ApJsonApiClient(
        baseUrl: Uri.parse('https://api.example.test/mobile'),
        authInterceptor: const ApBearerAuthInterceptor(
          _FixedTokenProvider(ApBearerToken('opaque-secret')),
        ),
        transport: transport,
      );

      final ApResult<ApApiResponse<Object?>> result = await client
          .send<Object?>(
            const ApApiRequest(
              method: ApHttpMethod.post,
              path: '/v1/families',
              correlationId: ApCorrelationId('corr-2'),
              idempotencyKey: ApIdempotencyKey('idem-2'),
              body: <String, Object?>{'display_name': 'Nhà Hoa Nắng'},
            ),
          );

      expect(result, isA<ApSuccess<ApApiResponse<Object?>>>());
      expect(
        transport.request?.uri.toString(),
        isNot(contains('opaque-secret')),
      );
      expect(
        transport.request?.uri,
        Uri.parse('https://api.example.test/mobile/v1/families'),
      );
      expect(
        transport.request?.headers['authorization'],
        'Bearer opaque-secret',
      );
      expect(transport.request?.headers['x-correlation-id'], 'corr-2');
      expect(transport.request?.headers['idempotency-key'], 'idem-2');
      expect(transport.request?.body, '{"display_name":"Nhà Hoa Nắng"}');
      expect(const ApBearerToken('opaque-secret').toString(), '[REDACTED]');
    },
  );

  test(
    'JSON client fails closed before transport when auth is unavailable',
    () async {
      final _RecordingTransport transport = _RecordingTransport(
        const ApRawHttpResponse(statusCode: 201, body: '{}'),
      );
      final ApJsonApiClient client = ApJsonApiClient(
        baseUrl: Uri.parse('https://api.example.test'),
        authInterceptor: const ApBearerAuthInterceptor(
          UnavailableApBearerTokenProvider(),
        ),
        transport: transport,
      );

      final ApResult<ApApiResponse<Object?>> result = await client
          .send<Object?>(
            const ApApiRequest(
              method: ApHttpMethod.get,
              path: '/v1/me',
              correlationId: ApCorrelationId('corr-auth'),
            ),
          );

      expect(result, isA<ApFailed<ApApiResponse<Object?>>>());
      final ApFailure failure =
          (result as ApFailed<ApApiResponse<Object?>>).failure;
      expect(failure.code, ApErrorCode.authorization);
      expect(failure.correlationId?.value, 'corr-auth');
      expect(transport.request, isNull);
    },
  );

  test(
    'JSON client maps typed transport failure and preserves correlation',
    () async {
      final ApJsonApiClient client = ApJsonApiClient(
        baseUrl: Uri.parse('https://api.example.test'),
        authInterceptor: const ApBearerAuthInterceptor(
          _FixedTokenProvider(ApBearerToken('opaque-secret')),
        ),
        transport: const _FailingTransport(
          ApTransportException(ApTransportFailureKind.offline),
        ),
      );

      final ApResult<ApApiResponse<Object?>> result = await client
          .send<Object?>(
            const ApApiRequest(
              method: ApHttpMethod.get,
              path: '/v1/me',
              correlationId: ApCorrelationId('corr-offline'),
            ),
          );

      final ApFailure failure =
          (result as ApFailed<ApApiResponse<Object?>>).failure;
      expect(failure.code, ApErrorCode.offline);
      expect(failure.retryable, isTrue);
      expect(failure.correlationId?.value, 'corr-offline');
    },
  );

  test('JSON client rejects an absolute request path', () async {
    final ApJsonApiClient client = ApJsonApiClient(
      baseUrl: Uri.parse('https://api.example.test'),
      authInterceptor: const ApBearerAuthInterceptor(
        _FixedTokenProvider(ApBearerToken('opaque-secret')),
      ),
      transport: _RecordingTransport(
        const ApRawHttpResponse(statusCode: 200, body: '{}'),
      ),
    );

    final ApResult<ApApiResponse<Object?>> result = await client.send<Object?>(
      const ApApiRequest(
        method: ApHttpMethod.get,
        path: 'https://untrusted.example/v1/me',
        correlationId: ApCorrelationId('corr-path'),
      ),
    );

    final ApFailure failure =
        (result as ApFailed<ApApiResponse<Object?>>).failure;
    expect(failure.code, ApErrorCode.unknown);
    expect(failure.retryable, isFalse);
  });
}

final class _FixedTokenProvider implements ApBearerTokenProvider {
  const _FixedTokenProvider(this.token);

  final ApBearerToken token;

  @override
  Future<ApBearerToken?> currentToken() async => token;
}

final class _RecordingTransport implements ApRawHttpTransport {
  _RecordingTransport(this.response);

  final ApRawHttpResponse response;
  ApRawHttpRequest? request;

  @override
  Future<ApRawHttpResponse> send(ApRawHttpRequest request) async {
    this.request = request;
    return response;
  }
}

final class _FailingTransport implements ApRawHttpTransport {
  const _FailingTransport(this.failure);

  final ApTransportException failure;

  @override
  Future<ApRawHttpResponse> send(ApRawHttpRequest request) async =>
      throw failure;
}
