import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../repositories/auth_repository.dart';

class RegisterUseCase {
  RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, Unit>> call({
    required String name,
    required String login,
    required String password,
    required String email,
  }) {
    return _repository.register(
      name: name,
      login: login,
      password: password,
      email: email,
    );
  }
}
