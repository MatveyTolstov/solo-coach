import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Общее логирование приложения. В release по умолчанию выключено.
class AppLogger {
  AppLogger._();

  static final Logger _log = Logger(
    filter: _AppLogFilter(),
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: false,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  static void v(String message, [Object? error, StackTrace? stackTrace]) {
    _log.t(message, error: error, stackTrace: stackTrace);
  }

  static void d(String message, [Object? error, StackTrace? stackTrace]) {
    _log.d(message, error: error, stackTrace: stackTrace);
  }

  static void i(String message, [Object? error, StackTrace? stackTrace]) {
    _log.i(message, error: error, stackTrace: stackTrace);
  }

  static void w(String message, [Object? error, StackTrace? stackTrace]) {
    _log.w(message, error: error, stackTrace: stackTrace);
  }

  static void e(
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    _log.e(message, error: error, stackTrace: stackTrace);
  }
}

class _AppLogFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) {
    if (kReleaseMode) {
      return event.level.index >= Level.warning.index;
    }
    return true;
  }
}
