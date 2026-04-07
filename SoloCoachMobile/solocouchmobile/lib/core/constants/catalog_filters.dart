/// Типичные значения из БД; при несовпадении строка всё равно уходит на API как фильтр.
abstract final class WorkoutFilterOptions {
  static const List<String> typeWorkouts = [
    'Гипертрофия',
    'Силовая',
    'Кардио',
    'На массу',
    'Функциональная',
  ];

  /// Должны совпадать со строками в БД (колонка complexity).
  static const List<String> complexities = [
    'Легко',
    'Среднее',
    'Сложно',
  ];
}

abstract final class ExerciseFilterOptions {
  static const List<String> complexities = [
    'Легко',
    'Среднее',
    'Сложно',
  ];
}
