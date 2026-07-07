import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../data/datasource/storage/storage_datasource.dart';
import '../../../domain/repositories/auth/auth_repository.dart';
import 'auth_state.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repo;
  final StorageDatasource _storage;

  AuthCubit(this._repo, this._storage) : super(const AuthState.initial());

  Future<void> devLogin() async {
    emit(const AuthState.loading());
    try {
      final user = await _repo.devLogin();
      emit(AuthState.authenticated(user: user));
    } catch (e) {
      emit(AuthState.error(e.toString()));
    }
  }

  Future<void> loadProfile() async {
    emit(const AuthState.loading());
    try {
      final user = await _repo.getProfile();
      emit(AuthState.authenticated(user: user));
    } catch (e) {
      emit(AuthState.error(e.toString()));
    }
  }

  Future<void> sendOtp(String phone) async {
    emit(const AuthState.loading());
    try {
      await _repo.sendOtp(phone);
      emit(AuthState.otpSent(phone: phone));
    } catch (e) {
      emit(AuthState.error(e.toString()));
    }
  }

  Future<void> verifyOtp({
    required String phone,
    required String token,
  }) async {
    emit(const AuthState.loading());
    try {
      final user = await _repo.verifyOtp(phone: phone, token: token);
      emit(AuthState.authenticated(user: user));
    } catch (e) {
      emit(AuthState.error(e.toString()));
    }
  }

  Future<void> updateProfile({
    required String displayName,
    String? username,
    String? bio,
    File? avatarFile,
  }) async {
    emit(const AuthState.loading());
    try {
      String? avatarUrl;
      if (avatarFile != null) {
        avatarUrl = await _storage.uploadAvatar(avatarFile);
      }
      final user = await _repo.updateProfile(
        displayName: displayName,
        username: username,
        bio: bio,
        avatarUrl: avatarUrl,
      );
      emit(AuthState.authenticated(user: user));
    } catch (e) {
      emit(AuthState.error(e.toString()));
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    emit(const AuthState.initial());
  }
}
