import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/exercise_entity.dart';
import '../../../domain/usecases/exercise/get_exercise_by_id_usecase.dart';

sealed class ExerciseDetailState {
  const ExerciseDetailState();
}

final class ExerciseDetailInitial extends ExerciseDetailState {
  const ExerciseDetailInitial();
}

final class ExerciseDetailLoading extends ExerciseDetailState {
  const ExerciseDetailLoading();
}

final class ExerciseDetailLoaded extends ExerciseDetailState {
  const ExerciseDetailLoaded(this.exercise);

  final ExerciseEntity exercise;
}

final class ExerciseDetailError extends ExerciseDetailState {
  const ExerciseDetailError(this.message);

  final String message;
}

class ExerciseDetailCubit extends Cubit<ExerciseDetailState> {
  ExerciseDetailCubit(this._getById) : super(const ExerciseDetailInitial());

  final GetExerciseByIdUseCase _getById;

  Future<void> load(int id) async {
    emit(const ExerciseDetailLoading());
    final result = await _getById(id);
    result.fold(
      (f) => emit(ExerciseDetailError(f.message ?? 'Ошибка загрузки')),
      (e) => emit(ExerciseDetailLoaded(e)),
    );
  }
}
