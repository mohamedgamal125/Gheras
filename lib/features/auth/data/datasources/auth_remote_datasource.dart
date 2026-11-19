import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_user_model.dart';

abstract class AuthRemoteDataSource {
  String? get currentUserId;
  Future<String> signIn(String email, String password);
  Future<void> signOut();
  Future<AppUserModel> fetchProfile(String userId);
  Future<void> sendPasswordReset(String email);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient _client;
  AuthRemoteDataSourceImpl(this._client);

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Future<String> signIn(String email, String password) async {
    final res = await _client.auth
        .signInWithPassword(email: email, password: password);
    final user = res.user;
    if (user == null) {
      throw const AuthException('Invalid login credentials');
    }
    return user.id;
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<AppUserModel> fetchProfile(String userId) async {
    final row = await _client
        .from('profiles')
        .select('id, full_name, role, is_active')
        .eq('id', userId)
        .single();
    return AppUserModel.fromJson(row);
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      _client.auth.resetPasswordForEmail(email);
}