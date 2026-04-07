import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/catalog_filters.dart';
import '../../../core/ui/app_error_dialog.dart';
import '../../../domain/entities/workout_entity.dart';
import '../../../domain/usecases/workout/get_workouts_page_usecase.dart';
import '../../../injection_container.dart';
import '../../bloc/workout/workouts_cubit.dart';
import 'workout_detail_page.dart';

class WorkoutsPage extends StatelessWidget {
  const WorkoutsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkoutsCubit(sl<GetWorkoutsPageUseCase>())..load(),
      child: const _WorkoutsView(),
    );
  }
}

class _WorkoutsView extends StatefulWidget {
  const _WorkoutsView();

  @override
  State<_WorkoutsView> createState() => _WorkoutsViewState();
}

class _WorkoutsViewState extends State<_WorkoutsView> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openFilters(BuildContext context) async {
    final cubit = context.read<WorkoutsCubit>();
    final state = cubit.state;
    String? type = state is WorkoutsLoaded ? state.typeWorkoutFilter : null;
    String? complexity = state is WorkoutsLoaded ? state.complexityFilter : null;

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
                    value: type,
                    decoration: const InputDecoration(
                      labelText: 'Тип тренировки',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Все'),
                      ),
                      ...WorkoutFilterOptions.typeWorkouts.map(
                        (t) => DropdownMenuItem<String?>(
                          value: t,
                          child: Text(t),
                        ),
                      ),
                    ],
                    onChanged: (v) => setLocal(() => type = v),
                  ),
                  const SizedBox(height: 12),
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
                      ...WorkoutFilterOptions.complexities.map(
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
                        typeWorkout: type,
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
    return BlocListener<WorkoutsCubit, WorkoutsState>(
      listenWhen: (p, c) => c is WorkoutsError && p is! WorkoutsError,
      listener: (context, state) {
        if (state is WorkoutsError) {
          showAppErrorDialog(
            context,
            message: state.message,
            onRetry: () => context.read<WorkoutsCubit>().refresh(),
          );
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Готовые программы'),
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
                    final cubit = context.read<WorkoutsCubit>();
                    final s = cubit.state;
                    final t = s is WorkoutsLoaded ? s.typeWorkoutFilter : null;
                    final c = s is WorkoutsLoaded ? s.complexityFilter : null;
                    cubit.applyFilters(
                      searchText: _searchCtrl.text,
                      typeWorkout: t,
                      complexity: c,
                    );
                  },
                ),
              ),
              onSubmitted: (v) {
                final cubit = context.read<WorkoutsCubit>();
                final s = cubit.state;
                final t = s is WorkoutsLoaded ? s.typeWorkoutFilter : null;
                final c = s is WorkoutsLoaded ? s.complexityFilter : null;
                cubit.applyFilters(
                  searchText: v,
                  typeWorkout: t,
                  complexity: c,
                );
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<WorkoutsCubit, WorkoutsState>(
              builder: (context, state) {
                switch (state) {
                  case WorkoutsInitial _:
                  case WorkoutsLoading _:
                    return const Center(child: CircularProgressIndicator());
                  case WorkoutsError _:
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
                                  context.read<WorkoutsCubit>().refresh(),
                              child: const Text('Повторить'),
                            ),
                          ],
                        ),
                      ),
                    );
                  case WorkoutsLoaded loaded:
                    if (loaded.items.isEmpty) {
                      return const Center(child: Text('Нет программ'));
                    }
                    return RefreshIndicator(
                      onRefresh: () =>
                          context.read<WorkoutsCubit>().refresh(),
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (n) {
                          if (n.metrics.pixels >=
                              n.metrics.maxScrollExtent - 280) {
                            context.read<WorkoutsCubit>().loadMore();
                          }
                          return false;
                        },
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            ...loaded.items.map(
                              (workout) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _WorkoutProgramCard(workout: workout),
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

class _WorkoutProgramCard extends StatelessWidget {
  const _WorkoutProgramCard({required this.workout});

  final WorkoutEntity workout;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => WorkoutDetailPage(id: workout.idWorkout),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      workout.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                workout.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.category_outlined, size: 18),
                    label: Text(workout.typeWorkout),
                  ),
                  Chip(
                    avatar: const Icon(Icons.timer_outlined, size: 18),
                    label: Text('${workout.duration} мин'),
                  ),
                  Chip(
                    avatar: Icon(
                      Icons.bolt_outlined,
                      size: 18,
                      color: _complexityColor(context, workout.complexity),
                    ),
                    label: Text(workout.complexity),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Color _complexityColor(BuildContext context, String complexity) {
  final value = complexity.toLowerCase();
  if (value.contains('легк') || value.contains('easy')) {
    return Colors.green;
  }
  if (value.contains('сред') || value.contains('medium')) {
    return Colors.orange;
  }
  if (value.contains('слож') || value.contains('hard')) {
    return Colors.red;
  }
  return Theme.of(context).colorScheme.primary;
}
