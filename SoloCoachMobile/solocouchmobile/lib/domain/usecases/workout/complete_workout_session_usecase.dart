import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../repositories/workout_session_repository.dart';

class CompleteWorkoutSessionUseCase {
  CompleteWorkoutSessionUseCase(this._repository);

  final WorkoutSessionRepository _repository;

  Future<Either<Failure, CompletedWorkoutSessionResult>> call({
    required int workoutId,
    required int durationMinutes,
    required DateTime date,
    String? status,
    int? calendarEntryId,
    required List<Map<String, dynamic>> logs,
  }) =>
      _repository.complete(
        workoutId: workoutId,
        durationMinutes: durationMinutes,
        date: date,
        status: status,
        calendarEntryId: calendarEntryId,
        logs: logs,
      );
}
