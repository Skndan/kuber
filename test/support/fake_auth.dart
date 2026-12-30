import 'package:kuber/features/profile/domain/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([this.user]);

  AuthUser? user;
  Exception? failure;
  bool signedOut = false;
  bool deleted = false;

  @override
  Stream<AuthUser?> watchUser() => Stream.value(user);

  @override
  Future<AuthUser?> signInWithGoogle() async {
    if (failure != null) throw failure!;
    return user;
  }

  @override
  Future<void> signOut() async => signedOut = true;

  @override
  Future<void> deleteRemoteData() async {
    if (user == null) throw const NotSignedInException();
    deleted = true;
  }
}
