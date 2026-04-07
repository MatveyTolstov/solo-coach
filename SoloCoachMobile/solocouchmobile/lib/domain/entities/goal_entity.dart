import 'package:equatable/equatable.dart';

class GoalEntity extends Equatable {
  const GoalEntity({
    required this.idGoal,
    required this.typeGoal,
    required this.targetWeight,
    required this.dateStart,
    required this.dateEnd,
    required this.status,
  });

  final int idGoal;
  final String typeGoal;
  final double targetWeight;
  final DateTime dateStart;
  final DateTime dateEnd;
  final String status;

  @override
  List<Object?> get props =>
      [idGoal, typeGoal, targetWeight, dateStart, dateEnd, status];
}
