import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/ui/app_error_dialog.dart';
import '../../../domain/usecases/workout/get_workout_by_id_usecase.dart';
import '../../bloc/workout/workout_detail_cubit.dart';
import '../../../injection_container.dart';
import '../exercises/exercise_detail_page.dart';
import 'workout_session_page.dart';

class WorkoutDetailPage extends StatelessWidget {
  const WorkoutDetailPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkoutDetailCubit(sl<GetWorkoutByIdUseCase>())..load(id),
      child: _WorkoutDetailView(
        workoutId: id,
        titleFallback: 'Тренировка #$id',
      ),
    );
  }
}

class _WorkoutDetailView extends StatelessWidget {
  const _WorkoutDetailView({
    required this.workoutId,
    required this.titleFallback,
  });

  final int workoutId;
  final String titleFallback;

  @override
  Widget build(BuildContext context) {
    return BlocListener<WorkoutDetailCubit, WorkoutDetailState>(
      listenWhen: (p, c) =>
          c is WorkoutDetailError && p is! WorkoutDetailError,
      listener: (context, state) {
        if (state is WorkoutDetailError) {
          showAppErrorDialog(
            context,
            message: state.message,
            onRetry: () =>
                context.read<WorkoutDetailCubit>().load(workoutId),
          );
        }
      },
      child: Scaffold(
      appBar: AppBar(title: BlocBuilder<WorkoutDetailCubit, WorkoutDetailState>(
        builder: (context, state) {
          final title = switch (state) {
            WorkoutDetailLoaded l => l.workout.name,
            _ => titleFallback,
          };
          return Text(title);
        },
      )),
      body: BlocBuilder<WorkoutDetailCubit, WorkoutDetailState>(
        builder: (context, state) {
          switch (state) {
            case WorkoutDetailInitial _:
            case WorkoutDetailLoading _:
              return const Center(child: CircularProgressIndicator());
            case WorkoutDetailError _:
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () =>
                          context.read<WorkoutDetailCubit>().load(workoutId),
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              );
            case WorkoutDetailLoaded l:
              final w = l.workout;
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    w.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  _Row(label: 'Тип', value: w.typeWorkout),
                  _Row(label: 'Сложность', value: w.complexity),
                  _Row(label: 'Длительность', value: '${w.duration} мин'),
                  if (w.trainingExercises.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Упражнения',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    ...w.trainingExercises.map(
                      (item) {
                        final ex = item.exercise;
                        final meta = StringBuffer('${item.sets}×${item.repetitions}')
                          ..write(' · отдых ${item.restTime} с');
                        if (ex.complexity != null && ex.complexity!.isNotEmpty) {
                          meta.write(' · ${ex.complexity}');
                        }
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ExerciseDetailPage(
                                    id: ex.idExercise,
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    ex.name,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    meta.toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                  ),
                                  if (ex.description != null &&
                                      ex.description!.trim().isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      ex.description!,
                                      style:
                                          Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => WorkoutSessionPage(workoutId: workoutId),
                        ),
                      );
                    },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Начать тренировку'),
                  ),
                ],
              );
          }
        },
      ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
