import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_user.dart';

class AuthRepository {
  const AuthRepository(this._client);

  final SupabaseClient _client;

  AppUser? get currentUser => _toUser(_client.auth.currentSession);

  Stream<AppUser?> get userChanges =>
      _client.auth.onAuthStateChange.map((state) => _toUser(state.session));

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': name},
    );
    if (response.session == null) {
      throw AuthException('Confirm your email first. Check your inbox.');
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() => _client.auth.signOut();

  static AppUser? _toUser(Session? session) {
    final user = session?.user;
    return user == null ? null : AppUser.fromSupabase(user);
  }
}
