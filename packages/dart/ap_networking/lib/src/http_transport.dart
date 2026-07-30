enum ApTransportFailureKind { offline, timeout, unavailable }

final class ApTransportException implements Exception {
  const ApTransportException(this.kind);

  final ApTransportFailureKind kind;
}

final class ApRawHttpRequest {
  const ApRawHttpRequest({
    required this.method,
    required this.uri,
    required this.headers,
    this.body,
  });

  final String method;
  final Uri uri;
  final Map<String, String> headers;
  final String? body;
}

final class ApRawHttpResponse {
  const ApRawHttpResponse({required this.statusCode, required this.body});

  final int statusCode;
  final String body;
}

abstract interface class ApRawHttpTransport {
  Future<ApRawHttpResponse> send(ApRawHttpRequest request);
}
