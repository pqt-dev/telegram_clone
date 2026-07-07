import 'user.dart';

class ContactEntity {
  final String id;
  final UserEntity user;
  final String? customName;
  final DateTime createdAt;

  const ContactEntity({
    required this.id,
    required this.user,
    this.customName,
    required this.createdAt,
  });

  String get displayName => customName ?? user.displayName;
}
