import 'package:flutter/foundation.dart';

/// ANSI colors for debug console output.
abstract final class AnsiColor {
  static const black = '\x1B[30m';
  static const red = '\x1B[31m';
  static const green = '\x1B[32m';
  static const yellow = '\x1B[33m';
  static const blue = '\x1B[34m';
  static const magenta = '\x1B[35m';
  static const cyan = '\x1B[36m';
  static const white = '\x1B[37m';
  static const reset = '\x1B[0m';
}

enum LogLevel { debug, info, warn, error }

extension on LogLevel {
  String get label => switch (this) {
    LogLevel.debug => 'DEBUG',
    LogLevel.info => 'INFO ',
    LogLevel.warn => 'WARN ',
    LogLevel.error => 'ERROR',
  };

  String get color => switch (this) {
    LogLevel.debug => AnsiColor.cyan,
    LogLevel.info => AnsiColor.green,
    LogLevel.warn => AnsiColor.yellow,
    LogLevel.error => AnsiColor.red,
  };
}

/// Shared debug logger. Release builds stay silent.
///
/// ```dart
/// AppLog.info('analytics', 'send expense_added');
/// AppLog.warn('fcm', 'token missing');
/// AppLog.error('widget', 'sync failed: $error');
/// ```
abstract final class AppLog {
  static void debug(String tag, Object? message) =>
      log(LogLevel.debug, tag, message);

  static void info(String tag, Object? message) =>
      log(LogLevel.info, tag, message);

  static void warn(String tag, Object? message) =>
      log(LogLevel.warn, tag, message);

  static void error(String tag, Object? message) =>
      log(LogLevel.error, tag, message);

  static void log(LogLevel level, String tag, Object? message) {
    if (!kDebugMode) return;
    // ignore: avoid_print
    print(formatAppLog(level: level, tag: tag, message: '$message'));
  }
}

/// Builds one colorized log line. Tests call this without printing.
String formatAppLog({
  required LogLevel level,
  required String tag,
  required String message,
  DateTime? now,
  bool color = true,
}) {
  final stamp = _stamp(now ?? DateTime.now());
  if (!color) {
    return '$stamp ${level.label} [$tag] $message';
  }
  return '${AnsiColor.white}$stamp${AnsiColor.reset} '
      '${level.color}${level.label}${AnsiColor.reset} '
      '${AnsiColor.magenta}[$tag]${AnsiColor.reset} '
      '${level.color}$message${AnsiColor.reset}';
}

String _stamp(DateTime time) {
  String two(int value) => value.toString().padLeft(2, '0');
  String three(int value) => value.toString().padLeft(3, '0');
  return '${two(time.hour)}:${two(time.minute)}:${two(time.second)}.'
      '${three(time.millisecond)}';
}
