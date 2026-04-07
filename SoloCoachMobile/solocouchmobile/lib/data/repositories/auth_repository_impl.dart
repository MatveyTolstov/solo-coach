import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/error/failures.dart';
import '../../core/network/dio_client.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._prefs);

  final AuthRemoteDataSource _remote;
  final SharedPreferences _prefs;

  @override
  Future<Either<Failure, Unit>> login({
    required String login,
    required String password,
  }) async {
    try {
      final token = await _remote.login(login: login, password: password);
      await DioClient.saveToken(_prefs, token);
      return right(unit);
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> register({
    required String name,
    required String login,
    required String password,
    required String email,
  }) async {
    try {
      final token = await _remote.register(
        name: name,
        login: login,
        password: password,
        email: email,
      );
      await DioClient.saveToken(_prefs, token);
      return right(unit);
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<void> logout() => DioClient.clearToken(_prefs);

  @override
  Future<bool> hasSession() async {
    final t = DioClient.readToken(_prefs);
    return t != null && t.isNotEmpty;
  }

  @override
  Future<String?> getToken() async => DioClient.readToken(_prefs);
}
