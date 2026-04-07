import 'package:fpdart/fpdart.dart';

import '../../core/error/failures.dart';

abstract class AuthRepository {
  Future<Either<Failure, Unit>> login({
    required String login,
    required String password,
  });

  Future<Either<Failure, Unit>> register({
    required String name,
    required String login,
    required String password,
    required String email,
  });

  Future<void> logout();

  Future<bool> hasSession();

  Future<String?> getToken();
}
