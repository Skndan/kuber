import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/session/domain/unlock_app_use_case.dart';

class ShellViewModel extends BaseModel {
  ShellViewModel({required UnlockAppUseCase unlockApp}) {
    unlock = bindCommand(Command0(() => guard(unlockApp.call)));
  }

  late final Command0<UnlockStatus> unlock;
}
