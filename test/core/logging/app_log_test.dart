import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/logging/app_log.dart';

void main() {
  final now = DateTime(2027, 1, 1, 18, 46, 12, 345);

  test('plain log line includes time, level, tag, and message', () {
    expect(
      formatAppLog(
        level: LogLevel.info,
        tag: 'widget',
        message: 'sync complete',
        now: now,
        color: false,
      ),
      '18:46:12.345 INFO  [widget] sync complete',
    );
  });

  test('colorized log line wraps level, tag, and message in ANSI colors', () {
    final line = formatAppLog(
      level: LogLevel.error,
      tag: 'fcm',
      message: 'token failed',
      now: now,
    );

    expect(line, contains('${AnsiColor.red}ERROR${AnsiColor.reset}'));
    expect(line, contains('${AnsiColor.magenta}[fcm]${AnsiColor.reset}'));
    expect(line, contains('${AnsiColor.red}token failed${AnsiColor.reset}'));
    expect(
      line,
      startsWith('${AnsiColor.white}18:46:12.345${AnsiColor.reset}'),
    );
  });

  test('ANSI palette matches the debug color set', () {
    expect(AnsiColor.black, '\x1B[30m');
    expect(AnsiColor.red, '\x1B[31m');
    expect(AnsiColor.green, '\x1B[32m');
    expect(AnsiColor.yellow, '\x1B[33m');
    expect(AnsiColor.blue, '\x1B[34m');
    expect(AnsiColor.magenta, '\x1B[35m');
    expect(AnsiColor.cyan, '\x1B[36m');
    expect(AnsiColor.white, '\x1B[37m');
    expect(AnsiColor.reset, '\x1B[0m');
  });

  test('AppLog methods stay silent-safe', () {
    expect(() => AppLog.debug('app', 'ready'), returnsNormally);
    expect(
      () => AppLog.info('analytics', 'send expense_added'),
      returnsNormally,
    );
    expect(() => AppLog.warn('fcm', 'token missing'), returnsNormally);
    expect(() => AppLog.error('widget', 'sync failed'), returnsNormally);
  });
}
