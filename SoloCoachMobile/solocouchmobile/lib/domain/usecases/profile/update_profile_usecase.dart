import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../entities/profile_entity.dart';
import '../../params/profile_update_params.dart';
import '../../repositories/profile_repository.dart';

class UpdateProfileUseCase {
  UpdateProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<Failure, ProfileEntity>> call(UpdateProfileParams params) =>
      _repository.updateProfile(params);
}
