import 'package:injectable/injectable.dart';

import '../../../domain/entities/user.dart';
import '../../../domain/repositories/auth/auth_repository.dart';
import '../../datasource/auth/auth_datasource.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthDatasource _datasource;

  AuthRepositoryImpl(this._datasource);

  @override
  bool get isAuthenticated => _datasource.isAuthenticated;

  @override
  String? get currentUserId => _datasource.currentUserId;

  @override
  Stream<bool> get authStateChanges => _datasource.authStateChanges;

  @override
  Future<UserEntity> devLogin() async {
    final model = await _datasource.devLogin();
    return model.toEntity();
  }

  @override
  Future<UserEntity> getProfile() async {
    final model = await _datasource.getProfile(_datasource.currentUserId!);
    return model.toEntity();
  }

  @override
  Future<void> sendOtp(String phone) => _datasource.sendOtp(phone);

  @override
  Future<UserEntity> verifyOtp({
    required String phone,
    required String token,
  }) async {
    final model = await _datasource.verifyOtp(phone: phone, token: token);
    return model.toEntity();
  }

  @override
  Future<UserEntity> updateProfile({
    required String displayName,
    String? username,
    String? bio,
    String? avatarUrl,
  }) async {
    final userId = _datasource.currentUserId!;
    final model = await _datasource.updateProfile(
      userId: userId,
      displayName: displayName,
      username: username,
      bio: bio,
      avatarUrl: avatarUrl,
    );
    return model.toEntity();
  }

  @override
  Future<void> signOut() => _datasource.signOut();
}
