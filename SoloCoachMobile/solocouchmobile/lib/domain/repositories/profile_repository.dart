import 'package:fpdart/fpdart.dart';

import '../../core/error/failures.dart';
import '../entities/goal_entity.dart';
import '../entities/profile_entity.dart';
import '../params/profile_update_params.dart';

abstract class ProfileRepository {
  Future<Either<Failure, ProfileEntity>> getProfile();

  Future<Either<Failure, List<GoalEntity>>> getGoals();

  Future<Either<Failure, ProfileEntity>> updateProfile(UpdateProfileParams params);
}
