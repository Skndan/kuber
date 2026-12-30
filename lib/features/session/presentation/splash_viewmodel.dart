import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/session/domain/start_session_use_case.dart';

class SplashViewModel extends BaseModel {
  SplashViewModel({required StartSessionUseCase startSession}) {
    this.startSession = bindCommand(Command0(() => guard(startSession.call)));
  }

  late final Command0<String> startSession;
}
