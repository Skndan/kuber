abstract interface class SessionRepository {
  String get userId;
  bool get isLoggedIn;
  Future<void> start({required String userId, required String suid});
  Future<void> markLoggedIn();
  Future<void> clear();
}
