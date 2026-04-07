import '../../domain/entities/goal_entity.dart';

class GoalModel {
  const GoalModel({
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

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    return GoalModel(
      idGoal: (json['idGoal'] as num).toInt(),
      typeGoal: json['typeGoal'] as String,
      targetWeight: (json['targetWeight'] as num).toDouble(),
      dateStart: DateTime.parse(json['dateStart'] as String),
      dateEnd: DateTime.parse(json['dateEnd'] as String),
      status: json['status'] as String,
    );
  }

  GoalEntity toEntity() => GoalEntity(
        idGoal: idGoal,
        typeGoal: typeGoal,
        targetWeight: targetWeight,
        dateStart: dateStart,
        dateEnd: dateEnd,
        status: status,
      );
}
