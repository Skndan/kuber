enum UnlockStatus { notRequired, unlocked, locked }

abstract interface class AppLock {
  bool get isEnabled;
  Future<bool> canAuthenticate();
  Future<bool> authenticate();
}

class UnlockAppUseCase {
  UnlockAppUseCase(this._lock);

  final AppLock _lock;

  Future<UnlockStatus> call() async {
    if (!_lock.isEnabled) return UnlockStatus.notRequired;
    if (!await _lock.canAuthenticate()) return UnlockStatus.notRequired;
    return await _lock.authenticate()
        ? UnlockStatus.unlocked
        : UnlockStatus.locked;
  }
}
