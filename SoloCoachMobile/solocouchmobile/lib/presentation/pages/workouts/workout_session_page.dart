import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/ui/app_error_dialog.dart';
import '../../../domain/entities/workout_entity.dart';
import '../../../domain/usecases/workout/complete_workout_session_usecase.dart';
import '../../../domain/usecases/workout/get_workout_by_id_usecase.dart';
import '../../../injection_container.dart';

/// Сегодняшний календарный день устройства (полдень локального времени), чтобы при
/// сохранении в UTC не «перепрыгивало» на вчера/завтра из‑за часового пояса.
DateTime _localCalendarTodayNoon() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day, 12);
}

class WorkoutSessionPage extends StatefulWidget {
  const WorkoutSessionPage({
    super.key,
    required this.workoutId,
    this.calendarEntryId,
  });

  final int workoutId;
  final int? calendarEntryId;

  @override
  State<WorkoutSessionPage> createState() => _WorkoutSessionPageState();
}

class _WorkoutSessionPageState extends State<WorkoutSessionPage> {
  WorkoutEntity? _workout;
  String? _loadError;
  bool _loading = true;
  bool _saving = false;

  final _durationCtrl = TextEditingController();

  /// По одному набору полей на упражнение из плана; иначе один общий блок.
  final List<_ExerciseInputs> _exerciseInputs = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    final result = await sl<GetWorkoutByIdUseCase>()(widget.workoutId);
    result.fold(
      (f) {
        final msg = f.message ?? 'Ошибка загрузки';
        setState(() {
          _loading = false;
          _loadError = msg;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) {
            return;
          }
          showAppErrorDialog(
            context,
            message: msg,
            onRetry: _load,
          );
        });
      },
      (w) {
        _durationCtrl.text = '${w.duration}';
        _exerciseInputs.clear();
        if (w.trainingExercises.isEmpty) {
          _exerciseInputs.add(
            _ExerciseInputs(
              label: 'Тренировка',
              sets: 3,
              reps: 10,
              weight: 20,
            ),
          );
        } else {
          for (final te in w.trainingExercises) {
            _exerciseInputs.add(
              _ExerciseInputs(
                label: te.exercise.name,
                sets: te.sets,
                reps: te.repetitions,
                weight: 20,
              ),
            );
          }
        }
        setState(() {
          _workout = w;
          _loading = false;
        });
      },
    );
  }

  @override
  void dispose() {
    _durationCtrl.dispose();
    for (final e in _exerciseInputs) {
      e.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final w = _workout;
    if (w == null) {
      return;
    }
    final duration = int.tryParse(_durationCtrl.text.trim());
    if (duration == null || duration < 1 || duration > 600) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Укажите длительность 1–600 мин')),
      );
      return;
    }

    final logs = <Map<String, dynamic>>[];
    for (final row in _exerciseInputs) {
      final sets = int.tryParse(row.setsCtrl.text.trim());
      final reps = int.tryParse(row.repsCtrl.text.trim());
      final weight = double.tryParse(row.weightCtrl.text.trim().replaceAll(',', '.'));
      if (sets == null || sets < 1 || reps == null || reps < 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Проверьте подходы и повторы: ${row.label}')),
        );
        return;
      }
      if (weight == null || weight < 0 || weight > 500) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Проверьте вес (кг): ${row.label}')),
        );
        return;
      }
      logs.add({
        'repetitions': reps,
        'sets': sets,
        'weight': weight,
        'status': null,
      });
    }

    setState(() => _saving = true);
    final result = await sl<CompleteWorkoutSessionUseCase>()(
      workoutId: widget.workoutId,
      durationMinutes: duration,
      date: _localCalendarTodayNoon(),
      status: 'Завершена',
      calendarEntryId: widget.calendarEntryId,
      logs: logs,
    );
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);

    result.fold(
      (f) {
        showAppErrorDialog(
          context,
          message: f.message ?? 'Ошибка сохранения',
          onRetry: _submit,
        );
      },
      (_) {
        sl<ValueNotifier<int>>().value++;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Тренировка сохранена')),
        );
        Navigator.of(context).pop(true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_workout?.name ?? 'Тренировка')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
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
                        onPressed: _load,
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      'Заполните фактические подходы и вес. Данные сохранятся в журнал.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _durationCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Длительность (мин)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Подходы',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    ..._exerciseInputs.map(
                      (row) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                row.label,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: row.setsCtrl,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      decoration: const InputDecoration(
                                        labelText: 'Подходы',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: row.repsCtrl,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      decoration: const InputDecoration(
                                        labelText: 'Повторы',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: row.weightCtrl,
                                      keyboardType: const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration: const InputDecoration(
                                        labelText: 'Вес (кг)',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: _saving ? null : _submit,
                      child: _saving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Завершить и сохранить'),
                    ),
                  ],
                ),
    );
  }
}

class _ExerciseInputs {
  _ExerciseInputs({
    required this.label,
    required int sets,
    required int reps,
    required double weight,
  })  : setsCtrl = TextEditingController(text: '$sets'),
        repsCtrl = TextEditingController(text: '$reps'),
        weightCtrl = TextEditingController(
          text: weight == weight.roundToDouble()
              ? '${weight.toInt()}'
              : '$weight',
        );

  final String label;
  final TextEditingController setsCtrl;
  final TextEditingController repsCtrl;
  final TextEditingController weightCtrl;

  void dispose() {
    setsCtrl.dispose();
    repsCtrl.dispose();
    weightCtrl.dispose();
  }
}
