import 'package:logger/logger.dart';

/// App-wide logger facade so call sites don't depend on the logging package.
class AppLogger {
  AppLogger._();

  static Logger _logger = Logger(
    printer: PrettyPrinter(methodCount: 0, errorMethodCount: 6, lineLength: 100),
  );

  /// Replace the underlying logger (e.g. silence logs in tests).
  static void configure(Logger logger) => _logger = logger;

  static void silence() => _logger = Logger(level: Level.off);

  static void d(String message) => _logger.d(message);

  static void i(String message) => _logger.i(message);

  static void w(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.w(message, error: error, stackTrace: stackTrace);

  static void e(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}
