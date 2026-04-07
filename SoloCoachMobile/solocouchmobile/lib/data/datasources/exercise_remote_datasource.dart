import 'package:dio/dio.dart';

import '../models/exercise_model.dart';
import '../models/paged_result_model.dart';

abstract class ExerciseRemoteDataSource {
  Future<List<ExerciseModel>> getAll();

  Future<PagedExercisesResultModel> getPaged({
    required int page,
    int pageSize,
    String? search,
    String? complexity,
  });

  Future<ExerciseModel> getById(int id);
}

class ExerciseRemoteDataSourceImpl implements ExerciseRemoteDataSource {
  ExerciseRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<ExerciseModel>> getAll() async {
    final response = await _dio.get<List<dynamic>>('/api/Exercise');
    final list = response.data ?? [];
    return list
        .map((e) => ExerciseModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<PagedExercisesResultModel> getPaged({
    required int page,
    int pageSize = 5,
    String? search,
    String? complexity,
  }) async {
    final q = <String, dynamic>{
      'page': page,
      'pageSize': pageSize,
    };
    if (search != null && search.trim().isNotEmpty) {
      q['search'] = search.trim();
    }
    if (complexity != null && complexity.trim().isNotEmpty) {
      q['complexity'] = complexity.trim();
    }
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/Exercise/paged',
      queryParameters: q,
    );
    final data = response.data;
    if (data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Пустой ответ',
      );
    }
    return PagedExercisesResultModel.fromJson(data);
  }

  @override
  Future<ExerciseModel> getById(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/Exercise/$id');
    final data = response.data;
    if (data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Пустой ответ',
      );
    }
    return ExerciseModel.fromJson(data);
  }
}
