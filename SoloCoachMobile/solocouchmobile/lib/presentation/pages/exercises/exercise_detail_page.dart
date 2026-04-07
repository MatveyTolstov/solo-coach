import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/ui/app_error_dialog.dart';
import '../../../domain/usecases/exercise/get_exercise_by_id_usecase.dart';
import '../../bloc/exercise/exercise_detail_cubit.dart';
import '../../../injection_container.dart';

class ExerciseDetailPage extends StatelessWidget {
  const ExerciseDetailPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ExerciseDetailCubit(sl<GetExerciseByIdUseCase>())..load(id),
      child: _ExerciseDetailView(
        exerciseId: id,
        titleFallback: 'Упражнение #$id',
      ),
    );
  }
}

class _ExerciseDetailView extends StatelessWidget {
  const _ExerciseDetailView({
    required this.exerciseId,
    required this.titleFallback,
  });

  final int exerciseId;
  final String titleFallback;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ExerciseDetailCubit, ExerciseDetailState>(
      listenWhen: (p, c) =>
          c is ExerciseDetailError && p is! ExerciseDetailError,
      listener: (context, state) {
        if (state is ExerciseDetailError) {
          showAppErrorDialog(
            context,
            message: state.message,
            onRetry: () =>
                context.read<ExerciseDetailCubit>().load(exerciseId),
          );
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: BlocBuilder<ExerciseDetailCubit, ExerciseDetailState>(
          builder: (context, state) {
            final title = switch (state) {
              ExerciseDetailLoaded l => l.exercise.name,
              _ => titleFallback,
            };
            return Text(title);
          },
        ),
      ),
      body: BlocBuilder<ExerciseDetailCubit, ExerciseDetailState>(
        builder: (context, state) {
          switch (state) {
            case ExerciseDetailInitial _:
            case ExerciseDetailLoading _:
              return const Center(child: CircularProgressIndicator());
            case ExerciseDetailError _:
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
                      onPressed: () => context
                          .read<ExerciseDetailCubit>()
                          .load(exerciseId),
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              );
            case ExerciseDetailLoaded l:
              final e = l.exercise;
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: CachedNetworkImage(
                        imageUrl: e.pictureUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (_, __, ___) => Container(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          alignment: Alignment.center,
                          child: const Icon(Icons.broken_image_outlined, size: 48),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (e.description != null && e.description!.isNotEmpty)
                    Text(
                      e.description!,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  if (e.complexity != null) ...[
                    const SizedBox(height: 12),
                    Text('Сложность: ${e.complexity}'),
                  ],
                ],
              );
          }
        },
      ),
      ),
    );
  }
}
