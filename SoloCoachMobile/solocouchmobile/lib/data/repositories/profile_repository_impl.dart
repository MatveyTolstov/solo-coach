import 'package:fpdart/fpdart.dart';

import '../../core/error/failures.dart';
import '../../core/network/dio_client.dart';
import '../../domain/entities/goal_entity.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/params/profile_update_params.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  Future<Either<Failure, ProfileEntity>> getProfile() async {
    try {
      final m = await _remote.getMe();
      return right(m.toEntity());
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, List<GoalEntity>>> getGoals() async {
    try {
      final list = await _remote.getGoals();
      return right(list.map((g) => g.toEntity()).toList());
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, ProfileEntity>> updateProfile(
    UpdateProfileParams params,
  ) async {
    try {
      final body = <String, dynamic>{};
      if (params.name != null && params.name!.trim().isNotEmpty) {
        body['name'] = params.name!.trim();
      }
      if (params.email != null && params.email!.trim().isNotEmpty) {
        body['email'] = params.email!.trim();
      }
      final m = params.metrics;
      if (m != null) {
        final metrics = <String, dynamic>{
          'idMetricsUser': m.idMetricsUser,
          'height': m.height,
          'weight': m.weight,
          'age': m.age,
          'gender': m.gender,
          'experienceLevel': m.experienceLevel,
          'activityLevel': m.activityLevel,
        };
        if (m.goalId != null) {
          metrics['goalId'] = m.goalId;
        }
        if (m.goalType != null && m.goalType!.trim().isNotEmpty) {
          metrics['goalType'] = m.goalType!.trim();
        }
        if (m.targetWeight != null) {
          metrics['targetWeight'] = m.targetWeight;
        }
        body['metrics'] = metrics;
      }
      final updated = await _remote.updateMe(body);
      return right(updated.toEntity());
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }
}
