import '../../../domain/entities/conversation.dart';
import '../message/message_model.dart';
import '../user/user_model.dart';

class ConversationModel {
  final String id;
  final String type;
  final String? name;
  final String? avatarUrl;
  final List<UserModel> members;
  final MessageModel? lastMessage;
  final String lastMessageAt;
  final int unreadCount;

  const ConversationModel({
    required this.id,
    required this.type,
    this.name,
    this.avatarUrl,
    required this.members,
    this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final membersJson =
        (json['conversation_members'] as List<dynamic>? ?? [])
            .map((m) => UserModel.fromJson(m['profiles'] as Map<String, dynamic>))
            .toList();

    final lastMsgJson = json['last_message'] as Map<String, dynamic>?;

    return ConversationModel(
      id: json['id'] as String,
      type: json['type'] as String? ?? 'direct',
      name: json['name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      members: membersJson,
      lastMessage:
          lastMsgJson != null ? MessageModel.fromJson(lastMsgJson) : null,
      lastMessageAt: json['last_message_at'] as String? ?? DateTime.now().toIso8601String(),
      unreadCount: json['unread_count'] as int? ?? 0,
    );
  }

  ConversationEntity toEntity() => ConversationEntity(
    id: id,
    type: type == 'group' ? ConversationType.group : ConversationType.direct,
    name: name,
    avatarUrl: avatarUrl,
    members: members.map((m) => m.toEntity()).toList(),
    lastMessage: lastMessage?.toEntity(),
    lastMessageAt: DateTime.parse(lastMessageAt),
    unreadCount: unreadCount,
  );
}
