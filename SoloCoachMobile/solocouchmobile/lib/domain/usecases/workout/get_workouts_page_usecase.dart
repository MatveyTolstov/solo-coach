import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../entities/paged_list_result.dart';
import '../../repositories/workout_repository.dart';

class GetWorkoutsPageUseCase {
  GetWorkoutsPageUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<Failure, PagedWorkoutsResult>> call({
    required int page,
    int pageSize = 5,
    String? search,
    String? typeWorkout,
    String? complexity,
  }) =>
      _repository.getPage(
        page: page,
        pageSize: pageSize,
        search: search,
        typeWorkout: typeWorkout,
        complexity: complexity,
      );
}
