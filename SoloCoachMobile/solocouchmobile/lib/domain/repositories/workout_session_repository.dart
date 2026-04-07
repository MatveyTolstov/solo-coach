import 'package:fpdart/fpdart.dart';

import '../../core/error/failures.dart';

/// Результат POST /api/WorkoutSession/complete (упрощённо — только id сессии).
class CompletedWorkoutSessionResult {
  const CompletedWorkoutSessionResult({required this.workoutUserId});

  final int workoutUserId;
}

abstract class WorkoutSessionRepository {
  Future<Either<Failure, CompletedWorkoutSessionResult>> complete({
    required int workoutId,
    required int durationMinutes,
    required DateTime date,
    String? status,
    int? calendarEntryId,
    required List<Map<String, dynamic>> logs,
  });
}
