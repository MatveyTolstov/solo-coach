import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../logging/app_logger.dart';

const int _maxBodyLength = 4000;

/// Логирует HTTP-запросы/ответы в debug. В release не добавляется к Dio.
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      final headers = _redactHeaders(options.headers);
      AppLogger.d(
        'HTTP → ${options.method} ${options.uri}\n'
        '  query: ${options.queryParameters}\n'
        '  headers: $headers\n'
        '  data: ${_stringify(options.data)}',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      AppLogger.d(
        'HTTP ← ${response.statusCode} ${response.requestOptions.uri}\n'
        '  data: ${_stringify(response.data)}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      final res = err.response;
      AppLogger.w(
        'HTTP ✗ ${err.type} ${err.requestOptions.method} ${err.requestOptions.uri}\n'
        '  status: ${res?.statusCode}\n'
        '  message: ${err.message}\n'
        '  data: ${_stringify(res?.data)}',
        err,
        err.stackTrace,
      );
    }
    handler.next(err);
  }
}

Map<String, dynamic> _redactHeaders(Map<String, dynamic> headers) {
  final copy = Map<String, dynamic>.from(headers);
  final auth = copy['Authorization'] ?? copy['authorization'];
  if (auth != null) {
    copy['Authorization'] = 'Bearer ***';
  }
  return copy;
}

String _stringify(Object? data) {
  if (data == null) return 'null';
  final s = data.toString();
  if (s.length <= _maxBodyLength) return s;
  return '${s.substring(0, _maxBodyLength)}… (${s.length} chars)';
}
