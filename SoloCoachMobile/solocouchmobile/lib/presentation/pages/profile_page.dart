import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/ui/app_error_dialog.dart';
import '../../domain/entities/goal_entity.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/params/profile_update_params.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/profile/profile_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (p, c) => c is ProfileError && p is! ProfileError,
      listener: (context, state) {
        if (state is ProfileError) {
          showAppErrorDialog(
            context,
            message: state.message,
            onRetry: () => context.read<ProfileCubit>().load(),
          );
        }
      },
      child: BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (prev, cur) =>
          prev is ProfileReady &&
          cur is ProfileReady &&
          prev.profile != cur.profile &&
          cur.lastError == null,
      listener: (context, state) {
        if (state is ProfileReady) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Профиль сохранён')));
        }
      },
      child: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          return switch (state) {
            ProfileInitial() || ProfileLoading() => Scaffold(
              appBar: AppBar(title: const Text('Профиль')),
              body: const Center(child: CircularProgressIndicator()),
            ),
            ProfileError() => Scaffold(
              appBar: AppBar(title: const Text('Профиль')),
              body: Center(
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
                        onPressed: () => context.read<ProfileCubit>().load(),
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ProfileReady() => _ProfileScaffold(state: state),
          };
        },
      ),
      ),
    );
  }
}

class _ProfileScaffold extends StatefulWidget {
  const _ProfileScaffold({required this.state});

  final ProfileReady state;

  @override
  State<_ProfileScaffold> createState() => _ProfileScaffoldState();
}

class _ProfileScaffoldState extends State<_ProfileScaffold> {
  bool _editingGoal = false;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        actions: [
          IconButton(
            tooltip: 'Обновить',
            onPressed: () => context.read<ProfileCubit>().load(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<ProfileCubit>().load(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (state.lastError != null) ...[
              MaterialBanner(
                content: Text(state.lastError!),
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
                actions: [
                  TextButton(
                    onPressed: () => context.read<ProfileCubit>().load(),
                    child: const Text('OK'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            _ProfileHeaderCard(profile: state.profile),
            const SizedBox(height: 16),
            if (state.profile.metrics != null &&
                state.profile.currentGoal != null)
              _WeightGoalCard(
                currentKg: state.profile.metrics!.weight,
                targetKg: state.profile.currentGoal!.targetWeight,
                goalTitle: state.profile.currentGoal!.typeGoal,
              ),
            if (state.profile.currentGoal != null) ...[
              const SizedBox(height: 16),
              _GoalDetailsCard(goal: state.profile.currentGoal!),
            ],
            const SizedBox(height: 16),
            if (!_editingGoal)
              FilledButton.tonalIcon(
                onPressed: () => setState(() => _editingGoal = true),
                icon: const Icon(Icons.edit),
                label: const Text('Редактировать цель'),
              ),
            if (_editingGoal) ...[
              _ProfileEditor(
                key: ValueKey(
                  '${state.profile.idUser}_${state.profile.metrics?.idMetricsUser ?? 0}',
                ),
                profile: state.profile,
                goals: state.goals,
                onDone: () => setState(() => _editingGoal = false),
              ),
            ],
            const SizedBox(height: 16),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: () {
                context.read<AuthBloc>().add(const AuthLogoutRequested());
              },
              icon: const Icon(Icons.logout),
              label: const Text('Выйти из аккаунта'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.profile});

  final ProfileEntity profile;

  @override
  Widget build(BuildContext context) {
    final subtitle = profile.metrics == null
        ? 'Заполните метрики ниже'
        : '${profile.metrics!.height.toStringAsFixed(0)} см · ${profile.metrics!.weight.toStringAsFixed(1)} кг';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.person,
                size: 32,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    profile.login,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeightGoalCard extends StatelessWidget {
  const _WeightGoalCard({
    required this.currentKg,
    required this.targetKg,
    required this.goalTitle,
  });

  final double currentKg;
  final double targetKg;
  final String goalTitle;

  @override
  Widget build(BuildContext context) {
    final lo = (currentKg < targetKg ? currentKg : targetKg) - 8;
    final hi = (currentKg > targetKg ? currentKg : targetKg) + 8;
    final span = hi - lo;
    final curT = span > 0 ? ((currentKg - lo) / span).clamp(0.0, 1.0) : 0.5;
    final tgtT = span > 0 ? ((targetKg - lo) / span).clamp(0.0, 1.0) : 0.5;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Вес и цель', style: Theme.of(context).textTheme.titleMedium),
            Text(
              goalTitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _WeightStat(
                    label: 'Сейчас',
                    value: '${currentKg.toStringAsFixed(1)} кг',
                  ),
                ),
                Expanded(
                  child: _WeightStat(
                    label: 'Цель',
                    value: '${targetKg.toStringAsFixed(1)} кг',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                return SizedBox(
                  height: 28,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                      Positioned(
                        left: curT * w - 6,
                        top: 2,
                        child: Tooltip(
                          message: 'Текущий вес',
                          child: Container(
                            width: 12,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: tgtT * w - 1,
                        top: 0,
                        child: Tooltip(
                          message: 'Целевой вес',
                          child: Container(
                            width: 2,
                            height: 28,
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 4),
            Text(
              'Шкала: от ${lo.toStringAsFixed(0)} до ${hi.toStringAsFixed(0)} кг',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeightStat extends StatelessWidget {
  const _WeightStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _GoalDetailsCard extends StatelessWidget {
  const _GoalDetailsCard({required this.goal});

  final GoalEntity goal;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat.yMMMd();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Цель из каталога',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(goal.typeGoal, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 4),
            Text(
              'Статус: ${goal.status}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              '${fmt.format(goal.dateStart)} — ${fmt.format(goal.dateEnd)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileEditor extends StatefulWidget {
  const _ProfileEditor({
    super.key,
    required this.profile,
    required this.goals,
    this.onDone,
  });

  final ProfileEntity profile;
  final List<GoalEntity> goals;
  final VoidCallback? onDone;

  @override
  State<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<_ProfileEditor> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _age;
  /// Рост и вес на слайдерах 35–250; при сохранении рост ограничивается 50–300 (API).
  late double _heightCm;
  late double _currentWeightKg;
  late double _targetWeightKg;
  String _gender = 'Мужчина';
  String? _experienceLevel;
  String? _activityLevel;
  String _goalType = 'Похудение';
  int? _goalId;

  static const _genders = ['Мужчина', 'Женщина', 'Другое'];
  static const _experienceLevels = ['Начинающий', 'Средний', 'Продвинутый'];
  static const _activityLevels = ['Лёгкая', 'Умеренная', 'Интенсивная'];
  static const _goalTypes = [
    'Похудение',
    'Набор мышечной массы',
    'Повышение выносливости',
    'Удержание веса',
  ];

  static const double _sliderMin = 35;
  static const double _sliderMax = 250;
  /// Деления слайдера: шаг 1 единицы (215 шагов от 35 до 250).
  static const int _sliderDivisions = 215;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    final m = p.metrics;
    _name = TextEditingController(text: p.name);
    _email = TextEditingController(text: p.email);
    _heightCm = (m?.height ?? 175).clamp(_sliderMin, _sliderMax);
    _currentWeightKg = (m?.weight ?? 75).clamp(_sliderMin, _sliderMax);
    _age = TextEditingController(text: m != null ? '${m.age}' : '25');
    if (m != null) {
      _gender = _genders.contains(m.gender) ? m.gender : 'Мужчина';
      _goalId = m.goalId;
    } else if (widget.goals.isNotEmpty) {
      _goalId = widget.goals.first.idGoal;
    }

    _experienceLevel = _normalizeFromList(
      m?.experienceLevel,
      _experienceLevels,
    );
    _activityLevel = _normalizeFromList(
      m?.activityLevel,
      _activityLevels,
    );

    final initialTarget = p.currentGoal?.targetWeight;
    _targetWeightKg = (initialTarget ?? _currentWeightKg).clamp(
      _sliderMin,
      _sliderMax,
    );
    _goalType = _normalizeGoalType(p.currentGoal?.typeGoal) ?? _goalType;
    // No need to pre-pick a goalId: server can create personal goals.
    _goalId = m?.goalId;
  }

  String? _normalizeGoalType(String? raw) {
    if (raw == null) return null;
    final s = raw.trim().toLowerCase();
    if (s.isEmpty) return null;

    bool hasAny(List<String> parts) => parts.any((p) => s.contains(p));

    if (hasAny(['похуд', 'снижен', 'потер'])) return 'Похудение';
    if (hasAny(['набор', 'мышц', 'массы', 'mass'])) {
      return 'Набор мышечной массы';
    }
    if (hasAny(['вынослив', 'кардио', 'enduran'])) {
      return 'Повышение выносливости';
    }
    if (hasAny(['удерж', 'поддерж', 'maintain'])) return 'Удержание веса';

    // Fallback: exact-ish match with our labels.
    for (final t in _goalTypes) {
      if (t.toLowerCase() == s) return t;
    }
    return null;
  }

  String? _normalizeFromList(String? value, List<String> allowed) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return allowed.firstWhere(
      (e) => e.toLowerCase() == trimmed.toLowerCase(),
      orElse: () => '',
    ).isEmpty
        ? null
        : allowed.firstWhere(
            (e) => e.toLowerCase() == trimmed.toLowerCase(),
          );
  }

  void _onGoalTypeChanged(String? v) {
    if (v == null) return;
    setState(() => _goalType = v);
  }

  String? _validateGoalLogic({
    required double currentWeight,
    required double desiredWeight,
  }) {
    if (currentWeight <= 0 || desiredWeight <= 0) {
      return 'Вес должен быть больше 0';
    }
    const sameEps = 1.0; // kg
    switch (_goalType) {
      case 'Похудение':
        if (desiredWeight >= currentWeight - sameEps) {
          return 'Для похудения желаемый вес должен быть меньше текущего';
        }
        return null;
      case 'Набор мышечной массы':
        if (desiredWeight <= currentWeight + sameEps) {
          return 'Для набора массы желаемый вес должен быть больше текущего';
        }
        return null;
      case 'Удержание веса':
        if ((desiredWeight - currentWeight).abs() > sameEps) {
          return 'Для удержания веса желаемый вес должен быть примерно равен текущему';
        }
        return null;
      case 'Повышение выносливости':
        // Not strictly tied to weight changes.
        return null;
    }
    return null;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _age.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // API: рост 50–300 см; слайдер 35–250 — поднимаем до допустимого диапазона.
    final height = _heightCm.clamp(50.0, 300.0);
    final weight = _currentWeightKg;
    final desiredWeight = _targetWeightKg;
    final age = int.tryParse(_age.text);
    if (age == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Проверьте возраст'),
        ),
      );
      return;
    }
    final logicError = _validateGoalLogic(
      currentWeight: weight,
      desiredWeight: desiredWeight,
    );
    if (logicError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(logicError)),
      );
      return;
    }

    final metricsId = widget.profile.metrics?.idMetricsUser ?? 0;
    final params = UpdateProfileParams(
      name: _name.text.trim(),
      email: _email.text.trim(),
      metrics: MetricsUpdateParams(
        idMetricsUser: metricsId,
        height: height,
        weight: weight,
        age: age,
        gender: _gender,
        experienceLevel: _experienceLevel,
        activityLevel: _activityLevel,
        // Prefer server-side goal creation based on type+desired weight.
        goalId: null,
        goalType: _goalType,
        targetWeight: desiredWeight,
      ),
    );

    await context.read<ProfileCubit>().save(params);
    widget.onDone?.call();
  }

  Widget _sliderBlock({
    required String label,
    required String unit,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleSmall),
            Text(
              '${value.round()} $unit',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(_sliderMin, _sliderMax),
          min: _sliderMin,
          max: _sliderMax,
          divisions: _sliderDivisions,
          label: '${value.round()} $unit',
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Цель и метрики',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            DropdownMenuFormField<String>(
              initialSelection: _goalType,
              label: const Text('Тип цели'),
              dropdownMenuEntries: _goalTypes
                  .map((v) => DropdownMenuEntry(value: v, label: v))
                  .toList(),
              onSelected: _onGoalTypeChanged,
            ),
            const SizedBox(height: 12),
            _sliderBlock(
              label: 'Желаемый вес',
              unit: 'кг',
              value: _targetWeightKg,
              onChanged: (v) => setState(() => _targetWeightKg = v),
            ),
            const SizedBox(height: 16),
            _sliderBlock(
              label: 'Рост',
              unit: 'см',
              value: _heightCm,
              onChanged: (v) => setState(() => _heightCm = v),
            ),
            const SizedBox(height: 8),
            _sliderBlock(
              label: 'Текущий вес',
              unit: 'кг',
              value: _currentWeightKg,
              onChanged: (v) => setState(() => _currentWeightKg = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _age,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Возраст',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownMenuFormField<String>(
              initialSelection: _gender,
              label: const Text('Пол'),
              dropdownMenuEntries: _genders
                  .map((g) => DropdownMenuEntry(value: g, label: g))
                  .toList(),
              onSelected: (v) {
                if (v != null) {
                  setState(() => _gender = v);
                }
              },
            ),
            const SizedBox(height: 12),
            DropdownMenuFormField<String>(
              initialSelection: _experienceLevel,
              label: const Text('Уровень опыта'),
              dropdownMenuEntries: _experienceLevels
                  .map((v) => DropdownMenuEntry(value: v, label: v))
                  .toList(),
              onSelected: (v) => setState(() => _experienceLevel = v),
            ),
            const SizedBox(height: 12),
            DropdownMenuFormField<String>(
              initialSelection: _activityLevel,
              label: const Text('Активность'),
              dropdownMenuEntries: _activityLevels
                  .map((v) => DropdownMenuEntry(value: v, label: v))
                  .toList(),
              onSelected: (v) => setState(() => _activityLevel = v),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('Сохранить'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onDone,
                    child: const Text('Отмена'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
