import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../entities/exercise_entity.dart';
import '../../repositories/exercise_repository.dart';

class GetExercisesUseCase {
  GetExercisesUseCase(this._repository);

  final ExerciseRepository _repository;

  Future<Either<Failure, List<ExerciseEntity>>> call() =>
      _repository.getAll();
}
