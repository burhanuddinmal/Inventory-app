import 'dart:developer' as developer;

class AppLogger {
  static const String _tag = 'InventoryApp';

  static void d(String message, {Object? error, StackTrace? stackTrace}) {
    _log('DEBUG', message, error: error, stackTrace: stackTrace);
  }

  static void i(String message, {Object? error, StackTrace? stackTrace}) {
    _log('INFO', message, error: error, stackTrace: stackTrace);
  }

  static void w(String message, {Object? error, StackTrace? stackTrace}) {
    _log('WARNING', message, error: error, stackTrace: stackTrace);
  }

  static void e(String message, {Object? error, StackTrace? stackTrace}) {
    _log('ERROR', message, error: error, stackTrace: stackTrace);
  }

  static void _log(String level, String message,
      {Object? error, StackTrace? stackTrace}) {
    developer.log(
      '[$level] $message',
      name: _tag,
      error: error,
      stackTrace: stackTrace,
      time: DateTime.now(),
    );
  }
}
