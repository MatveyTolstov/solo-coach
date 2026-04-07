import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/workout_entity.dart';
import '../../../domain/usecases/workout/get_workout_by_id_usecase.dart';

sealed class WorkoutDetailState {
  const WorkoutDetailState();
}

final class WorkoutDetailInitial extends WorkoutDetailState {
  const WorkoutDetailInitial();
}

final class WorkoutDetailLoading extends WorkoutDetailState {
  const WorkoutDetailLoading();
}

final class WorkoutDetailLoaded extends WorkoutDetailState {
  const WorkoutDetailLoaded(this.workout);

  final WorkoutEntity workout;
}

final class WorkoutDetailError extends WorkoutDetailState {
  const WorkoutDetailError(this.message);

  final String message;
}

class WorkoutDetailCubit extends Cubit<WorkoutDetailState> {
  WorkoutDetailCubit(this._getById) : super(const WorkoutDetailInitial());

  final GetWorkoutByIdUseCase _getById;

  Future<void> load(int id) async {
    emit(const WorkoutDetailLoading());
    final result = await _getById(id);
    result.fold(
      (f) => emit(WorkoutDetailError(f.message ?? 'Ошибка загрузки')),
      (w) => emit(WorkoutDetailLoaded(w)),
    );
  }
}
