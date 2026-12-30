import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/profile/domain/auth_repository.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';
import 'package:kuber/features/profile/domain/sign_in_with_google_use_case.dart';

class ProfileViewModel extends BaseModel {
  ProfileViewModel({
    required AuthRepository auth,
    required UserRepository users,
    required SessionRepository session,
    required SettingsRepository settings,
    required SignInWithGoogleUseCase signInWithGoogle,
  }) : _auth = auth,
       _users = users,
       _session = session,
       _settings = settings,
       _signInWithGoogle = signInWithGoogle {
    load = bindCommand(Command0(() => guard(_load)));
    signIn = bindCommand(Command0(() => guard(_signIn)));
    signOut = bindCommand(Command0(() => guard(_auth.signOut)));
    setBudgetAlert = bindCommand(
      Command1((v) => guard(() => _settings.setBudgetAlert(v))),
    );
  }

  final AuthRepository _auth;
  final UserRepository _users;
  final SessionRepository _session;
  final SettingsRepository _settings;
  final SignInWithGoogleUseCase _signInWithGoogle;
  late final Command0<void> load;
  late final Command0<void> signIn;
  late final Command0<void> signOut;
  late final Command1<void, bool> setBudgetAlert;

  late final Stream<AuthUser?> authUser = _auth.watchUser();
  User? user;
  bool get budgetAlert => _settings.budgetAlert;

  bool _isSynced = false;
  bool get isSynced => _isSynced;
  set isSynced(bool value) {
    _isSynced = value;
    notifyListeners();
  }

  Future<void> _load() async => user = await _users.get(_session.userId);

  Future<void> _signIn() async {
    await _signInWithGoogle();
    await _load();
  }
}
