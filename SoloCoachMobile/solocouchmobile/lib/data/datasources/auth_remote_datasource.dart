import 'package:dio/dio.dart';

abstract class AuthRemoteDataSource {
  Future<String> login({required String login, required String password});

  Future<String> register({
    required String name,
    required String login,
    required String password,
    required String email,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<String> login({
    required String login,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/login',
      queryParameters: {'login': login, 'password': password},
    );
    final data = response.data;
    if (data == null || data['token'] == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Нет токена в ответе',
      );
    }
    return data['token'] as String;
  }

  @override
  Future<String> register({
    required String name,
    required String login,
    required String password,
    required String email,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/register',
      data: {
        'name': name,
        'login': login,
        'password': password,
        'email': email,
      },
    );
    final data = response.data;
    if (data == null || data['token'] == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Нет токена в ответе',
      );
    }
    return data['token'] as String;
  }
}
