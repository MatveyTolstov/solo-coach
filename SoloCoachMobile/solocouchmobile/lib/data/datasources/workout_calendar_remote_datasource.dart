import 'package:dio/dio.dart';

import '../models/workout_calendar_model.dart';

abstract class WorkoutCalendarRemoteDataSource {
  Future<List<WorkoutCalendarModel>> getMine({DateTime? from, DateTime? to});

  Future<WorkoutCalendarModel> create(WorkoutCalendarModel body);

  Future<WorkoutCalendarModel> update(WorkoutCalendarModel body);

  Future<void> delete(int id);
}

class WorkoutCalendarRemoteDataSourceImpl implements WorkoutCalendarRemoteDataSource {
  WorkoutCalendarRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<WorkoutCalendarModel>> getMine({DateTime? from, DateTime? to}) async {
    final q = <String, dynamic>{};
    if (from != null) {
      q['from'] = from.toUtc().toIso8601String();
    }
    if (to != null) {
      q['to'] = to.toUtc().toIso8601String();
    }
    final response = await _dio.get<List<dynamic>>(
      '/api/WorkoutCalendar/me',
      queryParameters: q.isEmpty ? null : q,
    );
    final list = response.data ?? [];
    return list
        .map((e) => WorkoutCalendarModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<WorkoutCalendarModel> create(WorkoutCalendarModel body) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/WorkoutCalendar',
      data: body.toJson(),
    );
    final data = response.data;
    if (data == null) {
      throw DioException(requestOptions: response.requestOptions, message: 'Пустой ответ');
    }
    return WorkoutCalendarModel.fromJson(data);
  }

  @override
  Future<WorkoutCalendarModel> update(WorkoutCalendarModel body) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/WorkoutCalendar/${body.idWorkoutCalendar}',
      data: body.toJson(),
    );
    final data = response.data;
    if (data == null) {
      throw DioException(requestOptions: response.requestOptions, message: 'Пустой ответ');
    }
    return WorkoutCalendarModel.fromJson(data);
  }

  @override
  Future<void> delete(int id) async {
    await _dio.delete<void>('/api/WorkoutCalendar/$id');
  }
}
