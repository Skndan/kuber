import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import 'package:kuber/features/profile/domain/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client, {required String googleClientId})
    : _googleClientId = googleClientId;

  final SupabaseClient _client;
  final String _googleClientId;

  AuthUser? _map(User? user) {
    if (user == null) return null;
    final meta = user.userMetadata ?? const <String, dynamic>{};
    return AuthUser(
      id: user.id,
      name: (meta['name'] ?? meta['full_name']) as String?,
      avatarUrl: (meta['picture'] ?? meta['avatar_url']) as String?,
      isAnonymous: user.isAnonymous,
    );
  }

  @override
  Stream<AuthUser?> watchUser() =>
      _client.auth.onAuthStateChange.map((s) => _map(s.session?.user));

  @override
  Future<AuthUser?> signInWithGoogle() async {
    final google = GoogleSignIn(
      scopes: ['email'],
      serverClientId: _googleClientId,
    );
    final account = await google.signIn();
    if (account == null) return null;

    final tokens = await account.authentication;
    final accessToken = tokens.accessToken;
    final idToken = tokens.idToken;
    if (accessToken == null) throw Exception('No Access Token found.');
    if (idToken == null) throw Exception('No ID Token found.');

    // gotrue still marks this native ID-token path experimental.
    // ignore: experimental_member_use
    final response = await _client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );
    final user = _map(response.user);
    if (user == null) throw Exception('Sign in returned no user.');
    return user;
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<void> deleteRemoteData() async {
    final user = _client.auth.currentUser;
    if (user == null) throw const NotSignedInException();
    for (final table in ['budget', 'account', 'transaction', 'category']) {
      await _client.from(table).delete().eq('user_id', user.id);
    }
    await _client.auth.signOut();
  }
}
