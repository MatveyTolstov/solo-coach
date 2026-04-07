import 'package:fpdart/fpdart.dart';

import '../../core/error/failures.dart';
import '../entities/exercise_entity.dart';
import '../entities/paged_list_result.dart';

abstract class ExerciseRepository {
  Future<Either<Failure, List<ExerciseEntity>>> getAll();

  Future<Either<Failure, PagedExercisesResult>> getPage({
    required int page,
    int pageSize = 5,
    String? search,
    String? complexity,
  });

  Future<Either<Failure, ExerciseEntity>> getById(int id);
}
