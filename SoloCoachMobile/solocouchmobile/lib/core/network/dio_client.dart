import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_config.dart';
import '../error/failures.dart';
import '../logging/app_logger.dart';
import 'logging_interceptor.dart';

const _tokenKey = 'auth_token';

class DioClient {
  DioClient(
    this._prefs, {
    void Function()? onUnauthorized,
  }) : _onUnauthorized = onUnauthorized {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {'Accept': 'application/json'},
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _prefs.getString(_tokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (e, handler) async {
          final status = e.response?.statusCode;
          if (status == 401) {
            await _handleUnauthorized();
          }
          return handler.next(e);
        },
      ),
    );
    if (kDebugMode) {
      _dio.interceptors.add(LoggingInterceptor());
    }
  }

  final SharedPreferences _prefs;
  final void Function()? _onUnauthorized;
  DateTime? _lastUnauthorizedAt;
  late final Dio _dio;

  Dio get dio => _dio;

  Future<void> _handleUnauthorized() async {
    // Avoid spamming logout events when several requests fail at once.
    final now = DateTime.now();
    final last = _lastUnauthorizedAt;
    if (last != null && now.difference(last) < const Duration(seconds: 1)) {
      return;
    }
    _lastUnauthorizedAt = now;

    await clearToken(_prefs);
    _onUnauthorized?.call();
  }

  static Future<void> saveToken(SharedPreferences prefs, String token) =>
      prefs.setString(_tokenKey, token);

  static Future<void> clearToken(SharedPreferences prefs) =>
      prefs.remove(_tokenKey);

  static String? readToken(SharedPreferences prefs) =>
      prefs.getString(_tokenKey);

  static Failure mapDioError(Object e) {
    if (e is DioException) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      String? msg;
      if (data is String) {
        msg = data;
      } else if (data is Map && data['message'] != null) {
        msg = data['message'].toString();
      } else if (data is Map && data['title'] != null) {
        msg = data['title'].toString();
      }
      if (status == 401) {
        return AuthFailure(msg ?? 'Не авторизован');
      }
      return ServerFailure(msg ?? e.message ?? 'Ошибка сервера');
    }
    if (kDebugMode) {
      AppLogger.w('mapDioError (non-Dio): $e');
    }
    return NetworkFailure(e.toString());
  }
}
