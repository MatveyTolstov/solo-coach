import 'package:dio/dio.dart';

abstract class WorkoutSessionRemoteDataSource {
  Future<Map<String, dynamic>> complete(Map<String, dynamic> body);
}

class WorkoutSessionRemoteDataSourceImpl implements WorkoutSessionRemoteDataSource {
  WorkoutSessionRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<Map<String, dynamic>> complete(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/WorkoutSession/complete',
      data: body,
    );
    final data = response.data;
    if (data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Пустой ответ',
      );
    }
    return data;
  }
}
