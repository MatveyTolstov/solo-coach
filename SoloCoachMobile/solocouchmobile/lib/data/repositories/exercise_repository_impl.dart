import 'package:fpdart/fpdart.dart';

import '../../core/error/failures.dart';
import '../../core/network/dio_client.dart';
import '../../domain/entities/exercise_entity.dart';
import '../../domain/entities/paged_list_result.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../datasources/exercise_remote_datasource.dart';

class ExerciseRepositoryImpl implements ExerciseRepository {
  ExerciseRepositoryImpl(this._remote);

  final ExerciseRemoteDataSource _remote;

  @override
  Future<Either<Failure, PagedExercisesResult>> getPage({
    required int page,
    int pageSize = 5,
    String? search,
    String? complexity,
  }) async {
    try {
      final m = await _remote.getPaged(
        page: page,
        pageSize: pageSize,
        search: search,
        complexity: complexity,
      );
      return right(
        PagedExercisesResult(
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
  Future<Either<Failure, List<ExerciseEntity>>> getAll() async {
    try {
      final list = await _remote.getAll();
      return right(list.map((m) => m.toEntity()).toList());
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, ExerciseEntity>> getById(int id) async {
    try {
      final m = await _remote.getById(id);
      return right(m.toEntity());
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }
}
