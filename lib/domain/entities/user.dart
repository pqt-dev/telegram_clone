class UserEntity {
  final String id;
  final String phone;
  final String displayName;
  final String? username;
  final String? bio;
  final String? avatarUrl;
  final DateTime? lastSeen;
  final bool isOnline;

  const UserEntity({
    required this.id,
    required this.phone,
    required this.displayName,
    this.username,
    this.bio,
    this.avatarUrl,
    this.lastSeen,
    this.isOnline = false,
  });
}
