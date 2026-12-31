import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/features/session/domain/session_repository.dart';

class PrefsSessionRepository implements SessionRepository {
  PrefsSessionRepository(this._prefs);

  final LocalManager _prefs;

  @override
  String get userId => _prefs.getString(Pref.userId);

  /// Devices from the Isar builds have the flag but no usable user id.
  @override
  bool get isLoggedIn => _prefs.getBool(Pref.isLoggedIn) && userId.isNotEmpty;

  @override
  Future<void> start({required String userId, required String suid}) async {
    await _prefs.setString(Pref.suid, suid);
    await _prefs.setString(Pref.userId, userId);
  }

  @override
  Future<void> markLoggedIn() => _prefs.setBool(Pref.isLoggedIn, true);

  @override
  Future<void> clear() async {
    await _prefs.setBool(Pref.isLoggedIn, false);
    await _prefs.setString(Pref.userId, '');
    await _prefs.setString(Pref.suid, '');
  }
}
