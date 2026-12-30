import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/core/navigation/router_service.dart';

/// [BaseModel] is the ChangeNotifier owned by `BaseState`.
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

/// [BaseViewModel] is a mixin class to reuse the variables and functions on ViewModel to extend the
/// [BuildContext], [LocalManager] and [RouterService], so we do not need to
/// initialize to use, it will be auto initialized when they are invoked in the ViewModel
abstract mixin class BaseViewModel {
  /// [BuildContext] is used to identify the context of the page, it will be utilized in the ViewModel
  /// to handle the [Navigator] or [BottomSheet] or [Dialog]
  ///
  late BuildContext context;

  LocalManager localManager = LocalManager.instance;

  RouterService routerService = RouterService.instance;

  /// Function used to initialize the [BuildContext] for the ViewModel
  ///
  void setContext(BuildContext context);

  /// [init] will be called first when the ViewModel is declared
  ///
  void init() {}

  final formKey = GlobalKey<FormBuilderState>();
}
