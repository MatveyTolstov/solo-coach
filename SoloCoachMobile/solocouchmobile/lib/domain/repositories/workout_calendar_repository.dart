import 'package:fpdart/fpdart.dart';

import '../../core/error/failures.dart';
import '../entities/workout_calendar_entity.dart';

abstract class WorkoutCalendarRepository {
  Future<Either<Failure, List<WorkoutCalendarEntity>>> getMine({
    DateTime? from,
    DateTime? to,
  });

  Future<Either<Failure, WorkoutCalendarEntity>> create({
    required int workoutId,
    required DateTime date,
    String? status,
  });

  Future<Either<Failure, WorkoutCalendarEntity>> update(WorkoutCalendarEntity entry);

  Future<Either<Failure, void>> delete(int id);
}
