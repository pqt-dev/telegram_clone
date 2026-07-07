import '../../entities/user.dart';

abstract class AuthRepository {
  bool get isAuthenticated;
  String? get currentUserId;

  Future<UserEntity> devLogin();
  Future<UserEntity> getProfile();
  Future<void> sendOtp(String phone);
  Future<UserEntity> verifyOtp({required String phone, required String token});
  Future<UserEntity> updateProfile({
    required String displayName,
    String? username,
    String? bio,
    String? avatarUrl,
  });
  Future<void> signOut();
  Stream<bool> get authStateChanges;
}
