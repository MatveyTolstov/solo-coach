import '../../domain/entities/exercise_entity.dart';

class ExerciseModel {
  const ExerciseModel({
    required this.idExercise,
    required this.name,
    this.description,
    this.complexity,
    required this.pictureUrl,
  });

  final int idExercise;
  final String name;
  final String? description;
  final String? complexity;
  final String pictureUrl;

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel(
      idExercise: json['idExercise'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      complexity: json['complexity'] as String?,
      pictureUrl: json['pictureUrl'] as String,
    );
  }

  ExerciseEntity toEntity() => ExerciseEntity(
        idExercise: idExercise,
        name: name,
        description: description,
        complexity: complexity,
        pictureUrl: pictureUrl,
      );
}
