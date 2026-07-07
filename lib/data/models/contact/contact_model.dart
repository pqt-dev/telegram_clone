import '../../../domain/entities/contact.dart';
import '../user/user_model.dart';

class ContactModel {
  final String id;
  final UserModel user;
  final String? customName;
  final String createdAt;

  const ContactModel({
    required this.id,
    required this.user,
    this.customName,
    required this.createdAt,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: json['id'] as String,
      user: UserModel.fromJson(json['profiles'] as Map<String, dynamic>),
      customName: json['name'] as String?,
      createdAt: json['created_at'] as String,
    );
  }

  ContactEntity toEntity() => ContactEntity(
    id: id,
    user: user.toEntity(),
    customName: customName,
    createdAt: DateTime.parse(createdAt),
  );
}
