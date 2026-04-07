import 'goal_model.dart';
import 'metrics_user_model.dart';
import '../../domain/entities/profile_entity.dart';

class ProfileModel {
  const ProfileModel({
    required this.idUser,
    required this.name,
    required this.login,
    required this.email,
    this.metricsUserId,
    this.metrics,
    this.currentGoal,
  });

  final int idUser;
  final String name;
  final String login;
  final String email;
  final int? metricsUserId;
  final MetricsUserModel? metrics;
  final GoalModel? currentGoal;

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final metricsJson = json['metrics'] as Map<String, dynamic>?;
    final goalJson = json['currentGoal'] as Map<String, dynamic>?;
    return ProfileModel(
      idUser: (json['idUser'] as num).toInt(),
      name: json['name'] as String,
      login: json['login'] as String,
      email: json['email'] as String,
      metricsUserId: (json['metricsUserId'] as num?)?.toInt(),
      metrics:
          metricsJson != null ? MetricsUserModel.fromJson(metricsJson) : null,
      currentGoal: goalJson != null ? GoalModel.fromJson(goalJson) : null,
    );
  }

  ProfileEntity toEntity() => ProfileEntity(
        idUser: idUser,
        name: name,
        login: login,
        email: email,
        metricsUserId: metricsUserId,
        metrics: metrics?.toEntity(),
        currentGoal: currentGoal?.toEntity(),
      );
}
