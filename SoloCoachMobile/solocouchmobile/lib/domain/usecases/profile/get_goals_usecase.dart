import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../entities/goal_entity.dart';
import '../../repositories/profile_repository.dart';

class GetGoalsUseCase {
  GetGoalsUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<Failure, List<GoalEntity>>> call() => _repository.getGoals();
}
