import 'exercise_model.dart';
import 'workout_model.dart';

class PagedWorkoutsResultModel {
  const PagedWorkoutsResultModel({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  final List<WorkoutModel> items;
  final int totalCount;
  final int page;
  final int pageSize;

  factory PagedWorkoutsResultModel.fromJson(Map<String, dynamic> json) {
    final raw = json['items'] as List<dynamic>? ?? [];
    return PagedWorkoutsResultModel(
      items: raw
          .map((e) => WorkoutModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalCount: json['totalCount'] as int,
      page: json['page'] as int,
      pageSize: json['pageSize'] as int,
    );
  }
}

class PagedExercisesResultModel {
  const PagedExercisesResultModel({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  final List<ExerciseModel> items;
  final int totalCount;
  final int page;
  final int pageSize;

  factory PagedExercisesResultModel.fromJson(Map<String, dynamic> json) {
    final raw = json['items'] as List<dynamic>? ?? [];
    return PagedExercisesResultModel(
      items: raw
          .map((e) => ExerciseModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalCount: json['totalCount'] as int,
      page: json['page'] as int,
      pageSize: json['pageSize'] as int,
    );
  }
}
