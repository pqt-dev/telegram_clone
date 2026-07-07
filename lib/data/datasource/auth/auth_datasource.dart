import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/user/user_model.dart';

@lazySingleton
class AuthDatasource {
  final SupabaseClient _client;

  AuthDatasource(this._client);

  bool get isAuthenticated => _client.auth.currentUser != null;
  String? get currentUserId => _client.auth.currentUser?.id;

  Stream<bool> get authStateChanges => _client.auth.onAuthStateChange.map(
    (event) => event.session != null,
  );

  Future<UserModel> devLogin() async {
    final response = await _client.auth.signInAnonymously();
    final userId = response.user?.id;
    if (userId == null) throw Exception('Anonymous sign-in failed');
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data != null) return UserModel.fromJson(data);
    final newProfile = await _client
        .from('profiles')
        .insert({'id': userId, 'phone': 'dev', 'display_name': 'Dev User'})
        .select()
        .single();
    return UserModel.fromJson(newProfile);
  }

  Future<void> sendOtp(String phone) async {
    await _client.auth.signInWithOtp(phone: phone);
  }

  Future<UserModel> verifyOtp({
    required String phone,
    required String token,
  }) async {
    final response = await _client.auth.verifyOTP(
      phone: phone,
      token: token,
      type: OtpType.sms,
    );

    final userId = response.user?.id;
    if (userId == null) throw Exception('OTP verification failed');

    return _fetchOrCreateProfile(userId, phone);
  }

  Future<UserModel> _fetchOrCreateProfile(String userId, String phone) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (data != null) return UserModel.fromJson(data);

    final newProfile = await _client
        .from('profiles')
        .insert({'id': userId, 'phone': phone, 'display_name': 'User'})
        .select()
        .single();

    return UserModel.fromJson(newProfile);
  }

  Future<UserModel> getProfile(String userId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return UserModel.fromJson(data);
  }

  Future<UserModel> updateProfile({
    required String userId,
    required String displayName,
    String? username,
    String? bio,
    String? avatarUrl,
  }) async {
    final payload = <String, Object?>{
      'display_name': displayName,
      'username': username,
      'bio': bio,
      'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toIso8601String(),
    }..removeWhere((_, v) => v == null);

    final data = await _client
        .from('profiles')
        .update(payload)
        .eq('id', userId)
        .select()
        .single();

    return UserModel.fromJson(data);
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
