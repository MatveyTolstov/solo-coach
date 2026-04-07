import 'package:equatable/equatable.dart';

import 'exercise_entity.dart';
import 'workout_entity.dart';

class PagedWorkoutsResult extends Equatable {
  const PagedWorkoutsResult({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  final List<WorkoutEntity> items;
  final int totalCount;
  final int page;
  final int pageSize;

  bool get hasMore => page * pageSize < totalCount;

  @override
  List<Object?> get props => [items, totalCount, page, pageSize];
}

class PagedExercisesResult extends Equatable {
  const PagedExercisesResult({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  final List<ExerciseEntity> items;
  final int totalCount;
  final int page;
  final int pageSize;

  bool get hasMore => page * pageSize < totalCount;

  @override
  List<Object?> get props => [items, totalCount, page, pageSize];
}
