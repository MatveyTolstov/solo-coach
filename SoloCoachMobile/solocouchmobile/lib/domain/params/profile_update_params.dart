class MetricsUpdateParams {
  const MetricsUpdateParams({
    required this.idMetricsUser,
    required this.height,
    required this.weight,
    required this.age,
    required this.gender,
    this.experienceLevel,
    this.activityLevel,
    this.goalId,
    this.goalType,
    this.targetWeight,
  });

  final int idMetricsUser;
  final double height;
  final double weight;
  final int age;
  final String gender;
  final String? experienceLevel;
  final String? activityLevel;
  final int? goalId;
  final String? goalType;
  final double? targetWeight;
}

class UpdateProfileParams {
  const UpdateProfileParams({
    this.name,
    this.email,
    this.metrics,
  });

  final String? name;
  final String? email;
  final MetricsUpdateParams? metrics;
}
