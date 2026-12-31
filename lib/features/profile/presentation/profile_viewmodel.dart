import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';

class ProfileViewModel extends BaseModel {
  ProfileViewModel({
    required UserRepository users,
    required SessionRepository session,
    required SettingsRepository settings,
  }) : _users = users,
       _session = session,
       _settings = settings {
    load = bindCommand(Command0(() => guard(_load)));
    setBudgetAlert = bindCommand(
      Command1((v) => guard(() => _settings.setBudgetAlert(v))),
    );
  }

  final UserRepository _users;
  final SessionRepository _session;
  final SettingsRepository _settings;
  late final Command0<void> load;
  late final Command1<void, bool> setBudgetAlert;

  User? user;
  bool get budgetAlert => _settings.budgetAlert;

  Future<void> _load() async => user = await _users.get(_session.userId);
}
