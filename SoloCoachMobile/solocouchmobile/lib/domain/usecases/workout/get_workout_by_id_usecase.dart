import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../entities/workout_entity.dart';
import '../../repositories/workout_repository.dart';

class GetWorkoutByIdUseCase {
  GetWorkoutByIdUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<Failure, WorkoutEntity>> call(int id) =>
      _repository.getById(id);
}
