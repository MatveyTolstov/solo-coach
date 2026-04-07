import 'package:fpdart/fpdart.dart';

import '../../core/error/failures.dart';
import '../../core/network/dio_client.dart';
import '../../domain/entities/workout_calendar_entity.dart';
import '../../domain/repositories/workout_calendar_repository.dart';
import '../datasources/workout_calendar_remote_datasource.dart';
import '../models/workout_calendar_model.dart';

class WorkoutCalendarRepositoryImpl implements WorkoutCalendarRepository {
  WorkoutCalendarRepositoryImpl(this._remote);

  final WorkoutCalendarRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<WorkoutCalendarEntity>>> getMine({
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      final list = await _remote.getMine(from: from, to: to);
      return right(list.map((m) => m.toEntity()).toList());
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, WorkoutCalendarEntity>> create({
    required int workoutId,
    required DateTime date,
    String? status,
  }) async {
    try {
      final m = await _remote.create(
        WorkoutCalendarModel(
          idWorkoutCalendar: 0,
          userId: 0,
          workoutId: workoutId,
          date: date,
          status: status,
        ),
      );
      return right(m.toEntity());
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, WorkoutCalendarEntity>> update(
    WorkoutCalendarEntity entry,
  ) async {
    try {
      final m = await _remote.update(
        WorkoutCalendarModel(
          idWorkoutCalendar: entry.idWorkoutCalendar,
          userId: entry.userId,
          workoutId: entry.workoutId,
          date: entry.date,
          status: entry.status,
        ),
      );
      return right(m.toEntity());
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, void>> delete(int id) async {
    try {
      await _remote.delete(id);
      return right(null);
    } catch (e) {
      return left(DioClient.mapDioError(e));
    }
  }
}
