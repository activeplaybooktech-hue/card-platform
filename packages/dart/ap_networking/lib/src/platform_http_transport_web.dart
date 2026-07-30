import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'http_transport.dart';

ApRawHttpTransport createApPlatformHttpTransport() =>
    const _ApBrowserHttpTransport();

final class _ApBrowserHttpTransport implements ApRawHttpTransport {
  const _ApBrowserHttpTransport();

  static const Duration _timeout = Duration(seconds: 20);
  static const int _maxResponseBytes = 1024 * 1024;

  @override
  Future<ApRawHttpResponse> send(ApRawHttpRequest request) async {
    try {
      final web.Headers headers = web.Headers();
      request.headers.forEach(
        (String name, String value) => headers.append(name, value),
      );
      final web.RequestInit options = web.RequestInit(
        method: request.method,
        headers: headers,
        body: request.body?.toJS,
        credentials: 'omit',
      );
      final web.Response response = await web.window
          .fetch(request.uri.toString().toJS, options)
          .toDart
          .timeout(_timeout);
      final String body = (await response.text().toDart.timeout(
        _timeout,
      )).toDart;
      if (utf8.encode(body).length > _maxResponseBytes) {
        throw const ApTransportException(ApTransportFailureKind.unavailable);
      }
      if (response.status == 0) {
        throw const ApTransportException(ApTransportFailureKind.offline);
      }
      return ApRawHttpResponse(statusCode: response.status, body: body);
    } on ApTransportException {
      rethrow;
    } on TimeoutException {
      throw const ApTransportException(ApTransportFailureKind.timeout);
    } on Object {
      // Browsers deliberately hide CORS and network failure details. Do not
      // surface the raw exception because it may contain endpoint data.
      throw const ApTransportException(ApTransportFailureKind.unavailable);
    }
  }
}
