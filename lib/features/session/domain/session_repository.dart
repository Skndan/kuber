abstract interface class SessionRepository {
  int get userId;
  bool get isLoggedIn;
  Future<void> start({required int userId, required String suid});
  Future<void> markLoggedIn();
  Future<void> clear();
}
