import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/catalog_filters.dart';
import '../../../core/ui/app_error_dialog.dart';
import '../../../domain/entities/exercise_entity.dart';
import '../../../domain/usecases/exercise/get_exercises_page_usecase.dart';
import '../../../injection_container.dart';
import '../../bloc/exercise/exercises_cubit.dart';
import 'exercise_detail_page.dart';

class ExercisesPage extends StatelessWidget {
  const ExercisesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ExercisesCubit(sl<GetExercisesPageUseCase>())..load(),
      child: const _ExercisesView(),
    );
  }
}

class _ExercisesView extends StatefulWidget {
  const _ExercisesView();

  @override
  State<_ExercisesView> createState() => _ExercisesViewState();
}

class _ExercisesViewState extends State<_ExercisesView> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openFilters(BuildContext context) async {
    final cubit = context.read<ExercisesCubit>();
    final state = cubit.state;
    String? complexity =
        state is ExercisesLoaded ? state.complexityFilter : null;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Фильтры', style: Theme.of(ctx).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String?>(
                    value: complexity,
                    decoration: const InputDecoration(
                      labelText: 'Сложность',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Все'),
                      ),
                      ...ExerciseFilterOptions.complexities.map(
                        (c) => DropdownMenuItem<String?>(
                          value: c,
                          child: Text(c),
                        ),
                      ),
                    ],
                    onChanged: (v) => setLocal(() => complexity = v),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      cubit.applyFilters(
                        searchText: _searchCtrl.text,
                        complexity: complexity,
                      );
                    },
                    child: const Text('Применить'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ExercisesCubit, ExercisesState>(
      listenWhen: (p, c) => c is ExercisesError && p is! ExercisesError,
      listener: (context, state) {
        if (state is ExercisesError) {
          showAppErrorDialog(
            context,
            message: state.message,
            onRetry: () => context.read<ExercisesCubit>().refresh(),
          );
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Упражнения'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _openFilters(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Поиск по названию или описанию',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    final cubit = context.read<ExercisesCubit>();
                    final s = cubit.state;
                    final cx =
                        s is ExercisesLoaded ? s.complexityFilter : null;
                    cubit.applyFilters(
                      searchText: _searchCtrl.text,
                      complexity: cx,
                    );
                  },
                ),
              ),
              onSubmitted: (v) {
                final cubit = context.read<ExercisesCubit>();
                final s = cubit.state;
                final cx = s is ExercisesLoaded ? s.complexityFilter : null;
                cubit.applyFilters(searchText: v, complexity: cx);
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<ExercisesCubit, ExercisesState>(
              builder: (context, state) {
                switch (state) {
                  case ExercisesInitial _:
                  case ExercisesLoading _:
                    return const Center(child: CircularProgressIndicator());
                  case ExercisesError _:
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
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
                                  context.read<ExercisesCubit>().refresh(),
                              child: const Text('Повторить'),
                            ),
                          ],
                        ),
                      ),
                    );
                  case ExercisesLoaded loaded:
                    if (loaded.items.isEmpty) {
                      return const Center(child: Text('Нет упражнений'));
                    }
                    return RefreshIndicator(
                      onRefresh: () =>
                          context.read<ExercisesCubit>().refresh(),
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (n) {
                          if (n.metrics.pixels >=
                              n.metrics.maxScrollExtent - 280) {
                            context.read<ExercisesCubit>().loadMore();
                          }
                          return false;
                        },
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            ...loaded.items.map(
                              (exercise) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _ExerciseCard(exercise: exercise),
                              ),
                            ),
                            if (loaded.isLoadingMore)
                              const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                }
              },
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.exercise});

  final ExerciseEntity exercise;

  @override
  Widget build(BuildContext context) {
    final description = (exercise.description?.trim().isNotEmpty ?? false)
        ? exercise.description!
        : 'Нажмите, чтобы открыть технику выполнения и рекомендации.';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ExerciseDetailPage(id: exercise.idExercise),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 112,
                  height: 96,
                  child: CachedNetworkImage(
                    imageUrl: exercise.pictureUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    if (exercise.complexity != null) ...[
                      const SizedBox(height: 6),
                      Chip(
                        visualDensity: VisualDensity.compact,
                        avatar: const Icon(Icons.bolt_outlined, size: 16),
                        label: Text(exercise.complexity!),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
