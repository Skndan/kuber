import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/features/session/domain/session_repository.dart';

class PrefsSessionRepository implements SessionRepository {
  PrefsSessionRepository(this._prefs);

  final LocalManager _prefs;

  @override
  int get userId => _prefs.getInt(Pref.uid);

  @override
  bool get isLoggedIn => _prefs.getBool(Pref.isLoggedIn);

  @override
  Future<void> start({required int userId, required String suid}) async {
    await _prefs.setString(Pref.suid, suid);
    await _prefs.setInt(Pref.uid, userId);
  }

  @override
  Future<void> markLoggedIn() => _prefs.setBool(Pref.isLoggedIn, true);

  @override
  Future<void> clear() async {
    await _prefs.setBool(Pref.isLoggedIn, false);
    await _prefs.setInt(Pref.uid, 0);
    await _prefs.setString(Pref.suid, '');
  }
}
