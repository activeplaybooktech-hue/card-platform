import 'http_transport.dart';

ApRawHttpTransport createApPlatformHttpTransport() =>
    const _UnsupportedPlatformHttpTransport();

final class _UnsupportedPlatformHttpTransport implements ApRawHttpTransport {
  const _UnsupportedPlatformHttpTransport();

  @override
  Future<ApRawHttpResponse> send(ApRawHttpRequest request) async {
    throw const ApTransportException(ApTransportFailureKind.unavailable);
  }
}
