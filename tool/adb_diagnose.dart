import 'dart:convert';
import 'dart:io';

const _logPath = 'debug-af9d5b.log';
const _sessionId = 'af9d5b';

Future<void> main() async {
  final runId = 'pre-fix';

  await _log(
    runId: runId,
    hypothesisId: 'H0',
    location: 'tool/adb_diagnose.dart:main',
    message: 'Starting ADB diagnostics',
    data: {
      'cwd': Directory.current.path,
      'platform': Platform.operatingSystem,
      'dart': Platform.version.split(' ').first,
    },
  );

  await _runAndLog(
    runId: runId,
    hypothesisId: 'H1',
    location: 'tool/adb_diagnose.dart:_runAndLog',
    label: 'flutter doctor -v',
    exe: 'flutter',
    args: ['doctor', '-v'],
    timeoutSeconds: 90,
  );

  await _runAndLog(
    runId: runId,
    hypothesisId: 'H2',
    location: 'tool/adb_diagnose.dart:_runAndLog',
    label: 'adb version',
    exe: 'adb',
    args: ['version'],
    timeoutSeconds: 30,
  );

  await _runAndLog(
    runId: runId,
    hypothesisId: 'H2',
    location: 'tool/adb_diagnose.dart:_runAndLog',
    label: 'adb devices -l',
    exe: 'adb',
    args: ['devices', '-l'],
    timeoutSeconds: 30,
  );

  await _runAndLog(
    runId: runId,
    hypothesisId: 'H3',
    location: 'tool/adb_diagnose.dart:_runAndLog',
    label: 'adb get-state',
    exe: 'adb',
    args: ['get-state'],
    timeoutSeconds: 30,
  );

  await _runAndLog(
    runId: runId,
    hypothesisId: 'H4',
    location: 'tool/adb_diagnose.dart:_runAndLog',
    label: 'adb shell getprop ro.build.version.release',
    exe: 'adb',
    args: ['shell', 'getprop', 'ro.build.version.release'],
    timeoutSeconds: 30,
  );

  await _log(
    runId: runId,
    hypothesisId: 'H0',
    location: 'tool/adb_diagnose.dart:main',
    message: 'Finished ADB diagnostics',
    data: {},
  );
}

Future<void> _runAndLog({
  required String runId,
  required String hypothesisId,
  required String location,
  required String label,
  required String exe,
  required List<String> args,
  required int timeoutSeconds,
}) async {
  final started = DateTime.now().millisecondsSinceEpoch;
  await _log(
    runId: runId,
    hypothesisId: hypothesisId,
    location: location,
    message: 'Run command',
    data: {'label': label, 'exe': exe, 'args': args},
  );

  try {
    final result = await Process.run(
      exe,
      args,
      runInShell: true,
    ).timeout(Duration(seconds: timeoutSeconds));

    await _log(
      runId: runId,
      hypothesisId: hypothesisId,
      location: location,
      message: 'Command result',
      data: {
        'label': label,
        'exitCode': result.exitCode,
        'elapsedMs': DateTime.now().millisecondsSinceEpoch - started,
        'stdout': _truncate('${result.stdout}', 8000),
        'stderr': _truncate('${result.stderr}', 8000),
      },
    );
  } catch (e) {
    await _log(
      runId: runId,
      hypothesisId: hypothesisId,
      location: location,
      message: 'Command failed',
      data: {
        'label': label,
        'error': e.toString(),
        'elapsedMs': DateTime.now().millisecondsSinceEpoch - started,
      },
    );
  }
}

Future<void> _log({
  required String runId,
  required String hypothesisId,
  required String location,
  required String message,
  required Map<String, Object?> data,
}) async {
  // #region agent log
  final line = jsonEncode({
    'sessionId': _sessionId,
    'runId': runId,
    'hypothesisId': hypothesisId,
    'location': location,
    'message': message,
    'data': data,
    'timestamp': DateTime.now().millisecondsSinceEpoch,
  });
  await File(_logPath).writeAsString('$line\n', mode: FileMode.append);
  // #endregion
}

String _truncate(String s, int max) => s.length <= max ? s : '${s.substring(0, max)}…(truncated)';

