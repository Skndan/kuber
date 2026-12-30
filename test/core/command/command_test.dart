import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/core/command/result.dart';

void main() {
  test('Command0 starts idle', () {
    final command = Command0<int>(() async => const Result.ok(1));
    expect(command.running, isFalse);
    expect(command.result, isNull);
    expect(command.error, isFalse);
    expect(command.completed, isFalse);
    command.dispose();
  });

  test('Command0 stores Ok on success', () async {
    final command = Command0<int>(() async => const Result.ok(4));
    await command.execute();
    expect(command.running, isFalse);
    expect(command.completed, isTrue);
    expect((command.result as Ok<int>).value, 4);
    command.dispose();
  });

  test('Command0 stores Error when the action throws', () async {
    final command = Command0<int>(() async => throw Exception('boom'));
    await command.execute();
    expect(command.error, isTrue);
    expect((command.result as Error<int>).error, isA<Exception>());
    command.dispose();
  });

  test('Command0 ignores execute while running', () async {
    final started = Completer<void>();
    final finish = Completer<Result<int>>();
    var calls = 0;
    final command = Command0<int>(() {
      calls++;
      started.complete();
      return finish.future;
    });

    final first = command.execute();
    await started.future;
    final second = command.execute();
    expect(calls, 1);
    expect(command.running, isTrue);

    finish.complete(const Result.ok(1));
    await first;
    await second;
    expect(command.running, isFalse);
    command.dispose();
  });

  test('Command0 can finish after being disposed', () async {
    final finish = Completer<Result<int>>();
    final command = Command0<int>(() => finish.future);

    final execution = command.execute();
    command.dispose();
    finish.complete(const Result.ok(1));

    await expectLater(execution, completes);
  });

  test('Command1 passes the argument', () async {
    final command = Command1<String, int>(
      (value) async => Result.ok('n$value'),
    );
    await command.execute(3);
    expect((command.result as Ok<String>).value, 'n3');
    command.dispose();
  });

  test('clearResult drops the last result', () async {
    final command = Command0<int>(() async => const Result.ok(1));
    await command.execute();
    command.clearResult();
    expect(command.result, isNull);
    expect(command.completed, isFalse);
    command.dispose();
  });
}
