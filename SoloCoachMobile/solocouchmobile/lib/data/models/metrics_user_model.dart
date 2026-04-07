import '../../domain/entities/metrics_user_entity.dart';

class MetricsUserModel {
  const MetricsUserModel({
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

  factory MetricsUserModel.fromJson(Map<String, dynamic> json) {
    return MetricsUserModel(
      idMetricsUser: (json['idMetricsUser'] as num).toInt(),
      height: (json['height'] as num).toDouble(),
      weight: (json['weight'] as num).toDouble(),
      age: (json['age'] as num).toInt(),
      gender: json['gender'] as String,
      experienceLevel: json['experienceLevel'] as String?,
      activityLevel: json['activityLevel'] as String?,
      goalId: (json['goalId'] as num).toInt(),
    );
  }

  MetricsUserEntity toEntity() => MetricsUserEntity(
        idMetricsUser: idMetricsUser,
        height: height,
        weight: weight,
        age: age,
        gender: gender,
        experienceLevel: experienceLevel,
        activityLevel: activityLevel,
        goalId: goalId,
      );
}
