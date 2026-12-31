import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/unlock_app_use_case.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/product/db/schema/user.schema.dart';

class ShellViewModel extends BaseModel {
  ShellViewModel({
    required UnlockAppUseCase unlockApp,
    required UserRepository users,
    required SessionRepository session,
  }) : _users = users,
       _session = session {
    unlock = bindCommand(Command0(() => guard(unlockApp.call)));
    loadUser = bindCommand(Command0(() => guard(_loadUser)));
  }

  late final Command0<UnlockStatus> unlock;
  late final Command0<void> loadUser;

  final UserRepository _users;
  final SessionRepository _session;
  User? user;

  Future<void> _loadUser() async {
    user = await _users.get(_session.userId);
  }
}
