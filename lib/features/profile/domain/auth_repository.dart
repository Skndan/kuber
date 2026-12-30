/// The user signed in to a remote account.
class AuthUser {
  const AuthUser({
    required this.id,
    this.name,
    this.avatarUrl,
    this.isAnonymous = false,
  });

  final String id;
  final String? name;
  final String? avatarUrl;
  final bool isAnonymous;
}

class NotSignedInException implements Exception {
  const NotSignedInException();
}

abstract interface class AuthRepository {
  Stream<AuthUser?> watchUser();

  /// Returns null when the user cancels.
  Future<AuthUser?> signInWithGoogle();
  Future<void> signOut();

  /// Throws [NotSignedInException] when nobody is signed in.
  Future<void> deleteRemoteData();
}
