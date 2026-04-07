import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/workout_calendar_status.dart';
import '../../../core/ui/app_error_dialog.dart';
import '../../../domain/entities/workout_calendar_entity.dart';
import '../../../domain/entities/workout_entity.dart';
import '../../../domain/repositories/workout_calendar_repository.dart';
import '../../../domain/usecases/workout/get_workouts_usecase.dart';
import '../../../injection_container.dart';
import '../../bloc/calendar/training_calendar_cubit.dart';
import '../workouts/workout_detail_page.dart';
import '../workouts/workout_session_page.dart';

class TrainingCalendarPage extends StatelessWidget {
  const TrainingCalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TrainingCalendarCubit(
        sl<GetWorkoutsUseCase>(),
        sl<WorkoutCalendarRepository>(),
      )..load(DateTime(DateTime.now().year, DateTime.now().month)),
      child: const _TrainingCalendarView(),
    );
  }
}

class _TrainingCalendarView extends StatefulWidget {
  const _TrainingCalendarView();

  @override
  State<_TrainingCalendarView> createState() => _TrainingCalendarViewState();
}

class _TrainingCalendarViewState extends State<_TrainingCalendarView> {
  late final VoidCallback _refreshListener;

  static const List<String> _monthNames = [
    'Январь',
    'Февраль',
    'Март',
    'Апрель',
    'Май',
    'Июнь',
    'Июль',
    'Август',
    'Сентябрь',
    'Октябрь',
    'Ноябрь',
    'Декабрь',
  ];
  static const List<String> _weekDayNames = [
    'Понедельник',
    'Вторник',
    'Среда',
    'Четверг',
    'Пятница',
    'Суббота',
    'Воскресенье',
  ];

  late DateTime _visibleMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);
    _selectedDate = _dateOnly(DateTime.now());
    _refreshListener = () {
      if (!mounted) {
        return;
      }
      context.read<TrainingCalendarCubit>().load(_visibleMonth);
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      sl<ValueNotifier<int>>().addListener(_refreshListener);
    });
  }

  @override
  void dispose() {
    sl<ValueNotifier<int>>().removeListener(_refreshListener);
    super.dispose();
  }

  void _reloadVisibleMonth(BuildContext context) {
    context.read<TrainingCalendarCubit>().load(_visibleMonth);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TrainingCalendarCubit, TrainingCalendarState>(
      listenWhen: (p, c) =>
          c is TrainingCalendarError && p is! TrainingCalendarError,
      listener: (context, state) {
        if (state is TrainingCalendarError) {
          showAppErrorDialog(
            context,
            message: state.message,
            onRetry: () => _reloadVisibleMonth(context),
          );
        }
      },
      child: Scaffold(
      appBar: AppBar(title: const Text('Календарь тренировок')),
      floatingActionButton: BlocBuilder<TrainingCalendarCubit, TrainingCalendarState>(
        builder: (context, state) {
          if (state is! TrainingCalendarLoaded) {
            return const SizedBox.shrink();
          }
          return FloatingActionButton(
            onPressed: () => _showScheduleDialog(context, state.workouts),
            child: const Icon(Icons.add),
          );
        },
      ),
      body: BlocBuilder<TrainingCalendarCubit, TrainingCalendarState>(
        builder: (context, state) {
          switch (state) {
            case TrainingCalendarInitial _:
            case TrainingCalendarLoading _:
              return const Center(child: CircularProgressIndicator());
            case TrainingCalendarError _:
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
                        onPressed: () => _reloadVisibleMonth(context),
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                ),
              );
            case TrainingCalendarLoaded loaded:
              final schedule = _entriesByDate(loaded.entries);
              final selectedItems =
                  schedule[_dateOnly(_selectedDate)] ?? const <WorkoutCalendarEntity>[];

              return RefreshIndicator(
                onRefresh: () async => _reloadVisibleMonth(context),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _visibleMonth = DateTime(
                                        _visibleMonth.year,
                                        _visibleMonth.month - 1,
                                      );
                                      _reloadVisibleMonth(context);
                                    });
                                  },
                                  icon: const Icon(Icons.chevron_left),
                                ),
                                Expanded(
                                  child: Text(
                                    '${_monthNames[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _visibleMonth = DateTime(
                                        _visibleMonth.year,
                                        _visibleMonth.month + 1,
                                      );
                                      _reloadVisibleMonth(context);
                                    });
                                  },
                                  icon: const Icon(Icons.chevron_right),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Запланировано: ${_plannedCount(loaded.entries)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _MonthCalendarGrid(
                      month: _visibleMonth,
                      selectedDate: _selectedDate,
                      schedule: schedule,
                      onDateSelected: (date) {
                        setState(() => _selectedDate = date);
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'План на ${_formatDate(_selectedDate)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (selectedItems.isEmpty)
                      const Card(
                        child: ListTile(
                          leading: Icon(Icons.self_improvement_outlined),
                          title: Text('Нет записей'),
                          subtitle: Text(
                            'Нажмите + чтобы запланировать тренировку.',
                          ),
                        ),
                      )
                    else
                      ...selectedItems.map(
                        (entry) => _CalendarEntryTile(
                          entry: entry,
                          workoutName: _workoutName(loaded.workouts, entry.workoutId),
                          onOpenDetail: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    WorkoutDetailPage(id: entry.workoutId),
                              ),
                            );
                          },
                          onStartSession: () async {
                            final ok = await Navigator.of(context).push<bool>(
                              MaterialPageRoute<bool>(
                                builder: (_) => WorkoutSessionPage(
                                  workoutId: entry.workoutId,
                                  calendarEntryId: entry.idWorkoutCalendar,
                                ),
                              ),
                            );
                            if (ok == true && context.mounted) {
                              _reloadVisibleMonth(context);
                            }
                          },
                          onToggleDone: (done) {
                            context
                                .read<TrainingCalendarCubit>()
                                .setEntryCompleted(entry, done);
                          },
                          onDelete: () {
                            context
                                .read<TrainingCalendarCubit>()
                                .deleteEntry(entry.idWorkoutCalendar);
                          },
                        ),
                      ),
                  ],
                ),
              );
          }
        },
      ),
      ),
    );
  }

  Future<void> _showScheduleDialog(
    BuildContext context,
    List<WorkoutEntity> workouts,
  ) async {
    if (workouts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сначала загрузите программы на вкладке «Программы»')),
      );
      return;
    }
    var selectedId = workouts.first.idWorkout;
    var picked = _selectedDate;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              title: const Text('Запланировать'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: selectedId,
                    items: workouts
                        .map(
                          (w) => DropdownMenuItem(
                            value: w.idWorkout,
                            child: Text(w.name, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setLocal(() => selectedId = v);
                      }
                    },
                    decoration: const InputDecoration(labelText: 'Тренировка'),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: Text(
                      '${picked.day}.${picked.month}.${picked.year}',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: picked,
                        firstDate: DateTime.now().subtract(const Duration(days: 1)),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (d != null) {
                        setLocal(() => picked = d);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Отмена'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.read<TrainingCalendarCubit>().scheduleWorkout(
                          workoutId: selectedId,
                          date: DateTime(
                            picked.year,
                            picked.month,
                            picked.day,
                            12,
                          ),
                        );
                  },
                  child: const Text('Сохранить'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  int _plannedCount(List<WorkoutCalendarEntity> entries) {
    return entries
        .where((e) => e.status != WorkoutCalendarStatus.completed)
        .length;
  }

  Map<DateTime, List<WorkoutCalendarEntity>> _entriesByDate(
    List<WorkoutCalendarEntity> entries,
  ) {
    final map = <DateTime, List<WorkoutCalendarEntity>>{};
    for (final e in entries) {
      final d = _dateOnly(e.date.toLocal());
      map.putIfAbsent(d, () => []).add(e);
    }
    for (final list in map.values) {
      list.sort((a, b) => a.date.compareTo(b.date));
    }
    return map;
  }

  String _workoutName(List<WorkoutEntity> workouts, int workoutId) {
    try {
      return workouts.firstWhere((w) => w.idWorkout == workoutId).name;
    } catch (_) {
      return 'Тренировка #$workoutId';
    }
  }

  String _formatDate(DateTime date) {
    return '${_weekDayNames[date.weekday - 1]}, ${date.day} ${_monthNames[date.month - 1]}';
  }
}

class _CalendarEntryTile extends StatelessWidget {
  const _CalendarEntryTile({
    required this.entry,
    required this.workoutName,
    required this.onOpenDetail,
    required this.onStartSession,
    required this.onToggleDone,
    required this.onDelete,
  });

  final WorkoutCalendarEntity entry;
  final String workoutName;
  final VoidCallback onOpenDetail;
  final VoidCallback onStartSession;
  final ValueChanged<bool> onToggleDone;
  final VoidCallback onDelete;

  bool get _isDone => entry.status == WorkoutCalendarStatus.completed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.fitness_center_outlined),
              title: Text(workoutName),
              subtitle: Text(
                _isDone ? 'Выполнена' : 'Запланирована',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: _isDone ? 'Отметить запланированной' : 'Выполнено',
                    icon: Icon(
                      _isDone ? Icons.check_circle : Icons.check_circle_outline,
                      color: _isDone
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    onPressed: () => onToggleDone(!_isDone),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Удалить'),
                      ),
                    ],
                  ),
                ],
              ),
              onTap: onOpenDetail,
            ),
            if (!_isDone)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onStartSession,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Начать тренировку'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MonthCalendarGrid extends StatelessWidget {
  const _MonthCalendarGrid({
    required this.month,
    required this.selectedDate,
    required this.schedule,
    required this.onDateSelected,
  });

  static const List<String> _shortWeekDayNames = [
    'Пн',
    'Вт',
    'Ср',
    'Чт',
    'Пт',
    'Сб',
    'Вс',
  ];

  final DateTime month;
  final DateTime selectedDate;
  final Map<DateTime, List<WorkoutCalendarEntity>> schedule;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final firstWeekdayShift = (firstOfMonth.weekday + 6) % 7;
    final totalCells = ((firstWeekdayShift + daysInMonth + 6) ~/ 7) * 7;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: _shortWeekDayNames
                  .map(
                    (day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              itemCount: totalCells,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 0.88,
              ),
              itemBuilder: (context, index) {
                final day = index - firstWeekdayShift + 1;
                if (day < 1 || day > daysInMonth) {
                  return const SizedBox.shrink();
                }

                final date = DateTime(month.year, month.month, day);
                final entries = schedule[_dateOnly(date)] ?? const <WorkoutCalendarEntity>[];
                final isToday = _isSameDate(date, _dateOnly(DateTime.now()));
                final isSelected = _isSameDate(date, _dateOnly(selectedDate));

                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onDateSelected(date),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: isToday
                          ? Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 1.4,
                            )
                          : null,
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Text(
                            '$day',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                        if (entries.isNotEmpty)
                          Positioned(
                            right: 4,
                            bottom: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer
                                    : Theme.of(context).colorScheme.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${entries.length}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: isSelected
                                          ? Theme.of(context)
                                              .colorScheme
                                              .primaryContainer
                                          : Theme.of(context)
                                              .colorScheme
                                              .onPrimary,
                                    ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool _isSameDate(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}
