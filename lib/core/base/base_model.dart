import 'package:flutter/foundation.dart';
import 'package:kuber/core/command/command.dart';

/// Base for ViewModels. The route that creates a model also disposes it.
class BaseModel extends ChangeNotifier {
  final List<Command<dynamic>> _commands = [];

  /// Forwards [command] changes to this model's listeners and disposes
  /// [command] with the model.
  C bindCommand<C extends Command<dynamic>>(C command) {
    command.addListener(notifyListeners);
    _commands.add(command);
    return command;
  }

  @override
  void dispose() {
    for (final command in _commands) {
      command.removeListener(notifyListeners);
      command.dispose();
    }
    _commands.clear();
    super.dispose();
  }
}
