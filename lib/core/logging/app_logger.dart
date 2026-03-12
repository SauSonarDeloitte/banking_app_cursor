import 'package:talker/talker.dart';

import '../../app/service_locator.dart';

/// Thin wrapper around the shared [Talker] instance.
class AppLogger {
  static Talker get _talker => sl<Talker>();

  static void debug(String message, [Object? error, StackTrace? stackTrace]) {
    _talker.debug(message);
    if (error != null) {
      _talker.handle(error, stackTrace);
    }
  }

  static void info(String message) {
    _talker.info(message);
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    _talker.error(message);
    if (error != null) {
      _talker.handle(error, stackTrace);
    }
  }
}
