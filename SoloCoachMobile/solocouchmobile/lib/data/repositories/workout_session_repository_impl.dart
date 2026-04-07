import 'package:fpdart/fpdart.dart';

import '../../core/error/failures.dart';
import '../../core/network/dio_client.dart';
import '../../domain/repositories/workout_session_repository.dart';
import '../datasources/workout_session_remote_datasource.dart';

class WorkoutSessionRepositoryImpl implements WorkoutSessionRepository {
  WorkoutSessionRepositoryImpl(this._remote);

  final WorkoutSessionRemoteDataSource _remote;

  @override
  Future<Either<Failure, CompletedWorkoutSessionResult>> complete({
    required int workoutId,
    required int durationMinutes,
    required DateTime date,
    String? status,
    int? calendarEntryId,
    required List<Map<String, dynamic>> logs,
  }) async {
    try {
      final body = <String, dynamic>{
        'workoutId': workoutId,
        'duration': durationMinutes,
        'date': date.toUtc().toIso8601String(),
        'logs': logs,
      };
      if (status != null) {
        body['status'] = status;
      }
      if (calendarEntryId != null) {
        body['calendarEntryId'] = calendarEntryId;
      }

      final data = await _remote.complete(body);
      final wu = data['workoutUser'] as Map<String, dynamic>?;
      final id = wu?['idWorkoutUser'] as int?;
      if (id == null) {
        return left(const ServerFailure('Некорректный ответ сервера'));
      }
      return right(CompletedWorkoutSessionResult(workoutUserId: id));
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }
}
