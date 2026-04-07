import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/workout_calendar_status.dart';
import '../../../domain/entities/workout_calendar_entity.dart';
import '../../../domain/entities/workout_entity.dart';
import '../../../domain/repositories/workout_calendar_repository.dart';
import '../../../domain/usecases/workout/get_workouts_usecase.dart';

sealed class TrainingCalendarState {
  const TrainingCalendarState();
}

final class TrainingCalendarInitial extends TrainingCalendarState {
  const TrainingCalendarInitial();
}

final class TrainingCalendarLoading extends TrainingCalendarState {
  const TrainingCalendarLoading();
}

final class TrainingCalendarError extends TrainingCalendarState {
  const TrainingCalendarError(this.message);

  final String message;
}

final class TrainingCalendarLoaded extends TrainingCalendarState {
  const TrainingCalendarLoaded({
    required this.workouts,
    required this.entries,
    required this.visibleMonth,
  });

  final List<WorkoutEntity> workouts;
  final List<WorkoutCalendarEntity> entries;
  final DateTime visibleMonth;
}

class TrainingCalendarCubit extends Cubit<TrainingCalendarState> {
  TrainingCalendarCubit(
    this._getWorkouts,
    this._calendarRepository,
  ) : super(const TrainingCalendarInitial());

  final GetWorkoutsUseCase _getWorkouts;
  final WorkoutCalendarRepository _calendarRepository;

  Future<void> load(DateTime visibleMonth) async {
    emit(const TrainingCalendarLoading());
    final wResult = await _getWorkouts();
    await wResult.fold(
      (f) async {
        emit(TrainingCalendarError(f.message ?? 'Ошибка загрузки программ'));
      },
      (workouts) async {
        final first = DateTime(visibleMonth.year, visibleMonth.month, 1);
        final last =
            DateTime(visibleMonth.year, visibleMonth.month + 1, 0, 23, 59, 59);
        final cResult = await _calendarRepository.getMine(from: first, to: last);
        cResult.fold(
          (f) => emit(TrainingCalendarError(f.message ?? 'Ошибка календаря')),
          (entries) => emit(
            TrainingCalendarLoaded(
              workouts: workouts,
              entries: entries,
              visibleMonth: visibleMonth,
            ),
          ),
        );
      },
    );
  }

  Future<void> scheduleWorkout({
    required int workoutId,
    required DateTime date,
  }) async {
    final prev = state;
    if (prev is! TrainingCalendarLoaded) {
      return;
    }
    final result = await _calendarRepository.create(
      workoutId: workoutId,
      date: date,
      status: WorkoutCalendarStatus.planned,
    );
    result.fold(
      (f) => emit(prev),
      (_) => load(prev.visibleMonth),
    );
  }

  Future<void> setEntryCompleted(WorkoutCalendarEntity entry, bool completed) async {
    final prev = state;
    if (prev is! TrainingCalendarLoaded) {
      return;
    }
    final updated = WorkoutCalendarEntity(
      idWorkoutCalendar: entry.idWorkoutCalendar,
      userId: entry.userId,
      workoutId: entry.workoutId,
      date: entry.date,
      status: completed
          ? WorkoutCalendarStatus.completed
          : WorkoutCalendarStatus.planned,
    );
    final result = await _calendarRepository.update(updated);
    result.fold(
      (f) => emit(prev),
      (_) => load(prev.visibleMonth),
    );
  }

  Future<void> deleteEntry(int id) async {
    final prev = state;
    if (prev is! TrainingCalendarLoaded) {
      return;
    }
    final result = await _calendarRepository.delete(id);
    result.fold(
      (f) => emit(prev),
      (_) => load(prev.visibleMonth),
    );
  }
}
