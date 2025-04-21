import 'package:flutter/foundation.dart';

/// Logger utility class to control debug prints across the app
/// In production branch, all prints are disabled
class AppLogger {
  /// Whether debug logging is enabled
  /// Set to false for production branch to disable all print statements
  static const bool loggingEnabled = false;

  /// Print a debug message (only in debug mode or when logging is enabled)
  static void d(String message) {
    if (loggingEnabled) {
      print(message);
    }
  }

  /// Print an error message
  /// Critical errors will print even in production mode
  /// For non-critical errors, set criticalError to false to suppress in production
  static void e(String message, {bool criticalError = false}) {
    if (loggingEnabled || criticalError) {
      print('ERROR: $message');
    }
  }

  /// Print debug message using Flutter's debugPrint
  /// This will be completely stripped in release mode
  static void debug(String message) {
    if (loggingEnabled) {
      debugPrint(message);
    }
  }
}
