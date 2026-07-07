import 'message.dart';
import 'user.dart';

enum ConversationType { direct, group }

class ConversationEntity {
  final String id;
  final ConversationType type;
  final String? name;
  final String? avatarUrl;
  final List<UserEntity> members;
  final MessageEntity? lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;

  const ConversationEntity({
    required this.id,
    required this.type,
    this.name,
    this.avatarUrl,
    required this.members,
    this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
  });

  bool get isDirect => type == ConversationType.direct;
  bool get isGroup => type == ConversationType.group;

  String displayName(String currentUserId) {
    if (isGroup) return name ?? 'Group';
    final other = members.firstWhere(
      (m) => m.id != currentUserId,
      orElse: () => members.first,
    );
    return other.displayName;
  }

  String? displayAvatar(String currentUserId) {
    if (isGroup) return avatarUrl;
    final other = members.firstWhere(
      (m) => m.id != currentUserId,
      orElse: () => members.first,
    );
    return other.avatarUrl;
  }

  bool isOnline(String currentUserId) {
    if (isGroup) return false;
    final other = members.firstWhere(
      (m) => m.id != currentUserId,
      orElse: () => members.first,
    );
    return other.isOnline;
  }
}
