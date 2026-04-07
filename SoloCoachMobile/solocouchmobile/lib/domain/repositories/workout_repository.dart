import 'package:fpdart/fpdart.dart';

import '../../core/error/failures.dart';
import '../entities/paged_list_result.dart';
import '../entities/workout_entity.dart';

abstract class WorkoutRepository {
  Future<Either<Failure, List<WorkoutEntity>>> getAll();

  Future<Either<Failure, PagedWorkoutsResult>> getPage({
    required int page,
    int pageSize = 5,
    String? search,
    String? typeWorkout,
    String? complexity,
  });

  Future<Either<Failure, WorkoutEntity>> getById(int id);
}
