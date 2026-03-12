# Logging with Talker

This app uses the [Talker](https://pub.dev/packages/talker) ecosystem for logging.

## How logging is wired

- The global `Talker` instance is registered in `service_locator.dart` with `GetIt`.
- `AppLogger` is a thin wrapper around that shared `Talker` instance and should be used from feature code.
- `DioClient` uses `TalkerDioLogger` to log HTTP requests and responses.
- BLoC/Cubit events and transitions are logged via `AppTalkerBlocObserver`.
- A `/logs` route is available in the router that shows `TalkerScreen` hooked to the same `Talker` instance.

## Using `AppLogger` in code

Import the logger and call the appropriate method:

```dart
import 'package:banking_app_cursor/core/logging/app_logger.dart';

AppLogger.debug('Fetching accounts');
AppLogger.info('User logged in');
AppLogger.error('Transfer failed', error, stackTrace);
```

All of these methods delegate to the shared `Talker` instance, so they will appear in the console and in the Talker UI.

## Viewing logs in the app

- Navigate to the `/logs` route (for example, using `context.go('/logs')` in development).
- The `TalkerScreen` shows the current log history, filtering, and details provided by Talker.

