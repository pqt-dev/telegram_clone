import '../../../domain/entities/user.dart';

class UserModel {
  final String id;
  final String phone;
  final String displayName;
  final String? username;
  final String? bio;
  final String? avatarUrl;
  final String? lastSeen;
  final bool isOnline;

  const UserModel({
    required this.id,
    required this.phone,
    required this.displayName,
    this.username,
    this.bio,
    this.avatarUrl,
    this.lastSeen,
    this.isOnline = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      phone: json['phone'] as String? ?? '',
      displayName: json['display_name'] as String? ?? 'User',
      username: json['username'] as String?,
      bio: json['bio'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      lastSeen: json['last_seen'] as String?,
      isOnline: json['is_online'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'phone': phone,
    'display_name': displayName,
    'username': username,
    'bio': bio,
    'avatar_url': avatarUrl,
    'last_seen': lastSeen,
    'is_online': isOnline,
  };

  UserEntity toEntity() => UserEntity(
    id: id,
    phone: phone,
    displayName: displayName,
    username: username,
    bio: bio,
    avatarUrl: avatarUrl,
    lastSeen: lastSeen != null ? DateTime.tryParse(lastSeen!) : null,
    isOnline: isOnline,
  );
}
