import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:local_auth/local_auth.dart';
import 'package:kuber/features/session/domain/unlock_app_use_case.dart';

class AppLockService implements AppLock {
  AppLockService(this._prefs, {LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication();

  final LocalManager _prefs;
  final LocalAuthentication _auth;

  @override
  bool get isEnabled => _prefs.getBool(Pref.securityEnabled);

  @override
  Future<bool> canAuthenticate() async =>
      await _auth.canCheckBiometrics || await _auth.isDeviceSupported();

  @override
  Future<bool> authenticate() => _auth.authenticate(
    localizedReason: 'Please authenticate to show account balance',
    options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
  );
}
