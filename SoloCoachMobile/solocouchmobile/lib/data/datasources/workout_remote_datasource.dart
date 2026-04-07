import 'package:dio/dio.dart';

import '../models/paged_result_model.dart';
import '../models/workout_model.dart';

abstract class WorkoutRemoteDataSource {
  Future<List<WorkoutModel>> getAll();

  Future<PagedWorkoutsResultModel> getPaged({
    required int page,
    int pageSize,
    String? search,
    String? typeWorkout,
    String? complexity,
  });

  Future<WorkoutModel> getById(int id);
}

class WorkoutRemoteDataSourceImpl implements WorkoutRemoteDataSource {
  WorkoutRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<WorkoutModel>> getAll() async {
    final response = await _dio.get<List<dynamic>>('/api/Workout');
    final list = response.data ?? [];
    return list
        .map((e) => WorkoutModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<PagedWorkoutsResultModel> getPaged({
    required int page,
    int pageSize = 5,
    String? search,
    String? typeWorkout,
    String? complexity,
  }) async {
    final q = <String, dynamic>{
      'page': page,
      'pageSize': pageSize,
    };
    if (search != null && search.trim().isNotEmpty) {
      q['search'] = search.trim();
    }
    if (typeWorkout != null && typeWorkout.trim().isNotEmpty) {
      q['typeWorkout'] = typeWorkout.trim();
    }
    if (complexity != null && complexity.trim().isNotEmpty) {
      q['complexity'] = complexity.trim();
    }
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/Workout/paged',
      queryParameters: q,
    );
    final data = response.data;
    if (data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Пустой ответ',
      );
    }
    return PagedWorkoutsResultModel.fromJson(data);
  }

  @override
  Future<WorkoutModel> getById(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/Workout/$id');
    final data = response.data;
    if (data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Пустой ответ',
      );
    }
    return WorkoutModel.fromJson(data);
  }
}
