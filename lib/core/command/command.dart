import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kuber/core/command/result.dart';

typedef CommandAction0<T> = Future<Result<T>> Function();
typedef CommandAction1<T, A> = Future<Result<T>> Function(A argument);

/// Runs an async action and exposes whether it is running and its [Result].
///
/// Calls made while the action is running, or after [dispose], are ignored.
abstract class Command<T> extends ChangeNotifier {
  bool _running = false;
  bool _disposed = false;
  Result<T>? _result;

  bool get running => _running;
  Result<T>? get result => _result;
  bool get error => _result is Error<T>;
  bool get completed => _result is Ok<T>;

  void clearResult() {
    _result = null;
    _notify();
  }

  Future<void> _execute(CommandAction0<T> action) async {
    if (_running || _disposed) return;

    _running = true;
    _result = null;
    // Deferred so pages can start a command from initState without marking
    // an ancestor provider dirty while it is still mounting.
    scheduleMicrotask(_notify);

    try {
      _result = await action();
    } on Exception catch (error) {
      _result = Result.error(error);
    } finally {
      _running = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// A [Command] whose action takes no argument.
class Command0<T> extends Command<T> {
  Command0(this._action);
  final CommandAction0<T> _action;

  Future<void> execute() => _execute(_action);
}

/// A [Command] whose action takes one argument.
class Command1<T, A> extends Command<T> {
  Command1(this._action);
  final CommandAction1<T, A> _action;

  Future<void> execute(A argument) => _execute(() => _action(argument));
}

/// Runs [action] and wraps its value in [Ok]. Thrown exceptions become [Error].
Future<Result<T>> guard<T>(Future<T> Function() action) async =>
    Result.ok(await action());
