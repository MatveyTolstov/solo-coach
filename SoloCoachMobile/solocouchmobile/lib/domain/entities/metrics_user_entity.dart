import 'package:equatable/equatable.dart';

class MetricsUserEntity extends Equatable {
  const MetricsUserEntity({
    required this.idMetricsUser,
    required this.height,
    required this.weight,
    required this.age,
    required this.gender,
    this.experienceLevel,
    this.activityLevel,
    required this.goalId,
  });

  final int idMetricsUser;
  final double height;
  final double weight;
  final int age;
  final String gender;
  final String? experienceLevel;
  final String? activityLevel;
  final int goalId;

  @override
  List<Object?> get props => [
        idMetricsUser,
        height,
        weight,
        age,
        gender,
        experienceLevel,
        activityLevel,
        goalId,
      ];
}
