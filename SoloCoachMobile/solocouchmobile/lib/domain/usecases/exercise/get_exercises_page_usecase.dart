import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../entities/paged_list_result.dart';
import '../../repositories/exercise_repository.dart';

class GetExercisesPageUseCase {
  GetExercisesPageUseCase(this._repository);

  final ExerciseRepository _repository;

  Future<Either<Failure, PagedExercisesResult>> call({
    required int page,
    int pageSize = 5,
    String? search,
    String? complexity,
  }) =>
      _repository.getPage(
        page: page,
        pageSize: pageSize,
        search: search,
        complexity: complexity,
      );
}
