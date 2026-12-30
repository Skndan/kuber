import 'package:kuber/features/profile/domain/auth_repository.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/session/domain/unlock_app_use_case.dart';

class ShellViewModel extends BaseModel {
  ShellViewModel({
    required UnlockAppUseCase unlockApp,
    required AuthRepository auth,
  }) : _auth = auth {
    unlock = bindCommand(Command0(() => guard(unlockApp.call)));
  }

  late final Command0<UnlockStatus> unlock;

  final AuthRepository _auth;
  late final Stream<AuthUser?> authUser = _auth.watchUser();
}
