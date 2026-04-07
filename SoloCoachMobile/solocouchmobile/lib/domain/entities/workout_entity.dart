import 'package:equatable/equatable.dart';

import 'workout_training_exercise_entity.dart';

class WorkoutEntity extends Equatable {
  const WorkoutEntity({
    required this.idWorkout,
    required this.name,
    required this.description,
    required this.duration,
    required this.complexity,
    required this.typeWorkout,
    this.trainingExercises = const [],
  });

  final int idWorkout;
  final String name;
  final String description;
  final int duration;
  final String complexity;
  final String typeWorkout;
  final List<WorkoutTrainingExerciseEntity> trainingExercises;

  @override
  List<Object?> get props => [
        idWorkout,
        name,
        description,
        duration,
        complexity,
        typeWorkout,
        trainingExercises,
      ];
}
