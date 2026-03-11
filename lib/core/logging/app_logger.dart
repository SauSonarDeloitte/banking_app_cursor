import 'package:flutter/foundation.dart';

/// Simple app logger; in production can be wired to crash reporting.
class AppLogger {
  static void debug(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      // ignore: avoid_print
      print('[DEBUG] $message');
      if (error != null) {
        // ignore: avoid_print
        print(error);
        if (stackTrace != null) {
          // ignore: avoid_print
          print(stackTrace);
        }
      }
    }
  }

  static void info(String message) {
    if (kDebugMode) {
      // ignore: avoid_print
      print('[INFO] $message');
    }
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    // ignore: avoid_print
    print('[ERROR] $message');
    if (error != null) {
      // ignore: avoid_print
      print(error);
      if (stackTrace != null) {
        // ignore: avoid_print
        print(stackTrace);
      }
    }
  }
}
