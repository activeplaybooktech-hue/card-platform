import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'http_transport.dart';

ApRawHttpTransport createApPlatformHttpTransport() =>
    _ApIoHttpTransport(HttpClient());

final class _ApIoHttpTransport implements ApRawHttpTransport {
  _ApIoHttpTransport(this._client);

  final HttpClient _client;
  static const Duration _timeout = Duration(seconds: 20);
  static const int _maxResponseBytes = 1024 * 1024;

  @override
  Future<ApRawHttpResponse> send(ApRawHttpRequest request) async {
    try {
      final HttpClientRequest outgoing = await _client
          .openUrl(request.method, request.uri)
          .timeout(_timeout);
      request.headers.forEach(outgoing.headers.set);
      if (request.body case final String body) {
        outgoing.add(utf8.encode(body));
      }
      final HttpClientResponse incoming = await outgoing.close().timeout(
        _timeout,
      );
      final BytesBuilder bytes = BytesBuilder(copy: false);
      var receivedBytes = 0;
      await for (final List<int> chunk in incoming.timeout(_timeout)) {
        receivedBytes += chunk.length;
        if (receivedBytes > _maxResponseBytes) {
          throw const ApTransportException(ApTransportFailureKind.unavailable);
        }
        bytes.add(chunk);
      }
      return ApRawHttpResponse(
        statusCode: incoming.statusCode,
        body: utf8.decode(bytes.takeBytes(), allowMalformed: false),
      );
    } on ApTransportException {
      rethrow;
    } on TimeoutException {
      throw const ApTransportException(ApTransportFailureKind.timeout);
    } on SocketException {
      throw const ApTransportException(ApTransportFailureKind.offline);
    } on HandshakeException {
      throw const ApTransportException(ApTransportFailureKind.unavailable);
    } on HttpException {
      throw const ApTransportException(ApTransportFailureKind.unavailable);
    } on FormatException {
      throw const ApTransportException(ApTransportFailureKind.unavailable);
    }
  }
}
