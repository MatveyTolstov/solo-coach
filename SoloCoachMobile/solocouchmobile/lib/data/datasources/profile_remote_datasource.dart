import 'package:dio/dio.dart';

import '../models/goal_model.dart';
import '../models/profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getMe();

  Future<ProfileModel> updateMe(Map<String, dynamic> body);

  Future<List<GoalModel>> getGoals();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<ProfileModel> getMe() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/Profile/me');
    final data = response.data;
    if (data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Пустой ответ профиля',
      );
    }
    return ProfileModel.fromJson(data);
  }

  @override
  Future<ProfileModel> updateMe(Map<String, dynamic> body) async {
    final response =
        await _dio.put<Map<String, dynamic>>('/api/Profile/me', data: body);
    final data = response.data;
    if (data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Пустой ответ после сохранения',
      );
    }
    return ProfileModel.fromJson(data);
  }

  @override
  Future<List<GoalModel>> getGoals() async {
    final response = await _dio.get<List<dynamic>>('/api/Goal');
    final list = response.data ?? [];
    return list
        .map((e) => GoalModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
