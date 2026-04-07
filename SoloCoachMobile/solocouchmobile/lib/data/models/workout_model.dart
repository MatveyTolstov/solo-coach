import '../../domain/entities/workout_entity.dart';
import '../../domain/entities/workout_training_exercise_entity.dart';
import 'exercise_model.dart';

class WorkoutModel {
  const WorkoutModel({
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
  final List<WorkoutTrainingExerciseModel> trainingExercises;

  factory WorkoutModel.fromJson(Map<String, dynamic> json) {
    final raw = json['trainingExercises'] as List<dynamic>?;
    return WorkoutModel(
      idWorkout: json['idWorkout'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      duration: json['duration'] as int,
      complexity: json['complexity'] as String,
      typeWorkout: json['typeWorkout'] as String,
      trainingExercises: raw
              ?.map(
                (e) => WorkoutTrainingExerciseModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          const [],
    );
  }

  WorkoutEntity toEntity() => WorkoutEntity(
        idWorkout: idWorkout,
        name: name,
        description: description,
        duration: duration,
        complexity: complexity,
        typeWorkout: typeWorkout,
        trainingExercises:
            trainingExercises.map((e) => e.toEntity()).toList(),
      );
}

class WorkoutTrainingExerciseModel {
  const WorkoutTrainingExerciseModel({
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
  final int restTime;
  final ExerciseModel exercise;

  factory WorkoutTrainingExerciseModel.fromJson(Map<String, dynamic> json) {
    return WorkoutTrainingExerciseModel(
      idTrainingExercise: json['idTrainingExercise'] as int,
      executionOrder: json['executionOrder'] as int,
      repetitions: json['repetitions'] as int,
      sets: json['sets'] as int,
      restTime: json['restTime'] as int,
      exercise: ExerciseModel.fromJson(
        json['exercise'] as Map<String, dynamic>,
      ),
    );
  }

  WorkoutTrainingExerciseEntity toEntity() => WorkoutTrainingExerciseEntity(
        idTrainingExercise: idTrainingExercise,
        executionOrder: executionOrder,
        repetitions: repetitions,
        sets: sets,
        restTime: restTime,
        exercise: exercise.toEntity(),
      );
}
