import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../entities/workout_entity.dart';
import '../../repositories/workout_repository.dart';

class GetWorkoutsUseCase {
  GetWorkoutsUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<Failure, List<WorkoutEntity>>> call() => _repository.getAll();
}
