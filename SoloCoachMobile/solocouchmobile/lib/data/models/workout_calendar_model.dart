import '../../domain/entities/workout_calendar_entity.dart';

class WorkoutCalendarModel {
  const WorkoutCalendarModel({
    required this.idWorkoutCalendar,
    required this.userId,
    required this.workoutId,
    required this.date,
    this.status,
  });

  final int idWorkoutCalendar;
  final int userId;
  final int workoutId;
  final DateTime date;
  final String? status;

  factory WorkoutCalendarModel.fromJson(Map<String, dynamic> json) {
    return WorkoutCalendarModel(
      idWorkoutCalendar: json['idWorkoutCalendar'] as int,
      userId: json['userId'] as int,
      workoutId: json['workoutId'] as int,
      date: DateTime.parse(json['date'] as String),
      status: json['status'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'idWorkoutCalendar': idWorkoutCalendar,
        'userId': userId,
        'workoutId': workoutId,
        'date': date.toUtc().toIso8601String(),
        'status': status,
      };

  WorkoutCalendarEntity toEntity() => WorkoutCalendarEntity(
        idWorkoutCalendar: idWorkoutCalendar,
        userId: userId,
        workoutId: workoutId,
        date: date,
        status: status,
      );
}
