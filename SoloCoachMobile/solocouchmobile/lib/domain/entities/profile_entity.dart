import 'package:equatable/equatable.dart';

import 'goal_entity.dart';
import 'metrics_user_entity.dart';

class ProfileEntity extends Equatable {
  const ProfileEntity({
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
  final MetricsUserEntity? metrics;
  final GoalEntity? currentGoal;

  @override
  List<Object?> get props =>
      [idUser, name, login, email, metricsUserId, metrics, currentGoal];
}
