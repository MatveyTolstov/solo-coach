import 'package:equatable/equatable.dart';

class WorkoutCalendarEntity extends Equatable {
  const WorkoutCalendarEntity({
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

  @override
  List<Object?> get props =>
      [idWorkoutCalendar, userId, workoutId, date, status];
}
