import 'package:kuber/features/session/domain/unlock_app_use_case.dart';

class FakeLock implements AppLock {
  FakeLock({this.isEnabled = true, this.supported = true, this.ok = true});

  @override
  final bool isEnabled;
  final bool supported;
  final bool ok;
  int authenticateCalls = 0;

  @override
  Future<bool> canAuthenticate() async => supported;

  @override
  Future<bool> authenticate() async {
    authenticateCalls++;
    return ok;
  }
}
