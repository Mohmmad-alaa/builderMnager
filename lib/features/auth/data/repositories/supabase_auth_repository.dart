import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/error/guard.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  @override
  Stream<AppUser?> authStateChanges() =>
      _auth.onAuthStateChange.map((state) => _toAppUser(state.session?.user));

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) => guardAsync(() async {
    final response = await _auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );

    final user = _toAppUser(response.user);
    if (user == null) {
      throw const AppFailure('تعذّر إنشاء الجلسة، حاول مرة أخرى');
    }
    return user;
  });

  @override
  Future<void> signOut() => guardAsync(_auth.signOut);

  AppUser? _toAppUser(User? user) {
    if (user == null) return null;
    return AppUser(id: user.id, email: user.email);
  }
}
