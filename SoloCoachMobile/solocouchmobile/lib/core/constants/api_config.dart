/// Базовый URL API (без завершающего `/`).
/// Эмулятор Android: `http://10.0.2.2:5219` вместо localhost.
/// Переопределение: `flutter run --dart-define=API_BASE_URL=https://...`
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5219',
  );
}
