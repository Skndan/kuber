import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/session/domain/user_repository.dart';
import 'package:kuber/features/profile/domain/auth_repository.dart';
import 'package:kuber/features/profile/domain/profile_sync_repository.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';

class SignInWithGoogleUseCase {
  SignInWithGoogleUseCase({
    required AuthRepository auth,
    required UserRepository users,
    required SessionRepository session,
    required ProfileSyncRepository profileSync,
    required SettingsRepository settings,
  }) : _auth = auth,
       _users = users,
       _session = session,
       _profileSync = profileSync,
       _settings = settings;

  final AuthRepository _auth;
  final UserRepository _users;
  final SessionRepository _session;
  final ProfileSyncRepository _profileSync;
  final SettingsRepository _settings;

  /// Signs in, links the local user and syncs the remote profile.
  /// Returns null when the user cancels.
  Future<AuthUser?> call() async {
    final authUser = await _auth.signInWithGoogle();
    if (authUser == null) return null;

    final userId = _session.userId;
    final user = await _users.get(userId);
    if (user != null) {
      user
        ..isAnonymous = false
        ..avatarUrl = authUser.avatarUrl
        ..name = authUser.name;
      await _users.save(user);
    }

    if (await _profileSync.hasRemoteProfile()) {
      await _session.start(userId: userId, suid: authUser.id);
    } else {
      await _profileSync.upsert(
        RemoteProfile(
          suid: authUser.id,
          persona: user?.personaType,
          bottomNavMenus: user?.bottomNavMenus,
          dashboardWidgets: user?.dashboardWidgets,
          budgetAlert: _settings.budgetAlert,
          reminderEnabled: _settings.reminderEnabled,
          reminderTime: _settings.reminderTime,
        ),
      );
    }
    return authUser;
  }
}
