import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../entities/exercise_entity.dart';
import '../../repositories/exercise_repository.dart';

class GetExerciseByIdUseCase {
  GetExerciseByIdUseCase(this._repository);

  final ExerciseRepository _repository;

  Future<Either<Failure, ExerciseEntity>> call(int id) =>
      _repository.getById(id);
}
