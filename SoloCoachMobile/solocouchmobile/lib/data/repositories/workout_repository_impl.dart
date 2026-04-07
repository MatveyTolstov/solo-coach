import 'package:fpdart/fpdart.dart';

import '../../core/error/failures.dart';
import '../../core/network/dio_client.dart';
import '../../domain/entities/paged_list_result.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/repositories/workout_repository.dart';
import '../datasources/workout_remote_datasource.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  WorkoutRepositoryImpl(this._remote);

  final WorkoutRemoteDataSource _remote;

  @override
  Future<Either<Failure, PagedWorkoutsResult>> getPage({
    required int page,
    int pageSize = 5,
    String? search,
    String? typeWorkout,
    String? complexity,
  }) async {
    try {
      final m = await _remote.getPaged(
        page: page,
        pageSize: pageSize,
        search: search,
        typeWorkout: typeWorkout,
        complexity: complexity,
      );
      return right(
        PagedWorkoutsResult(
          items: m.items.map((e) => e.toEntity()).toList(),
          totalCount: m.totalCount,
          page: m.page,
          pageSize: m.pageSize,
        ),
      );
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, List<WorkoutEntity>>> getAll() async {
    try {
      final list = await _remote.getAll();
      return right(list.map((m) => m.toEntity()).toList());
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, WorkoutEntity>> getById(int id) async {
    try {
      final m = await _remote.getById(id);
      return right(m.toEntity());
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }
}
