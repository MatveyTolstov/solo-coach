import 'package:equatable/equatable.dart';

class ExerciseEntity extends Equatable {
  const ExerciseEntity({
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

  @override
  List<Object?> get props =>
      [idExercise, name, description, complexity, pictureUrl];
}
