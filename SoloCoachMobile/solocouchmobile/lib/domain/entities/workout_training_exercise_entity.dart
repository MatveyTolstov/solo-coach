import 'package:equatable/equatable.dart';

import 'exercise_entity.dart';

class WorkoutTrainingExerciseEntity extends Equatable {
  const WorkoutTrainingExerciseEntity({
    required this.idTrainingExercise,
    required this.executionOrder,
    required this.repetitions,
    required this.sets,
    required this.restTime,
    required this.exercise,
  });

  final int idTrainingExercise;
  final int executionOrder;
  final int repetitions;
  final int sets;
  /// Секунды отдыха между подходами.
  final int restTime;
  final ExerciseEntity exercise;

  @override
  List<Object?> get props =>
      [idTrainingExercise, executionOrder, repetitions, sets, restTime, exercise];
}
