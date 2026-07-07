import '../../../domain/entities/message.dart';

class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String? content;
  final String type;
  final String? mediaUrl;
  final String? replyToId;
  final bool isDeleted;
  final String createdAt;

  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    this.content,
    required this.type,
    this.mediaUrl,
    this.replyToId,
    this.isDeleted = false,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      senderId: json['sender_id'] as String,
      content: json['content'] as String?,
      type: json['type'] as String? ?? 'text',
      mediaUrl: json['media_url'] as String?,
      replyToId: json['reply_to_id'] as String?,
      isDeleted: json['is_deleted'] as bool? ?? false,
      createdAt: json['created_at'] as String,
    );
  }

  MessageEntity toEntity() => MessageEntity(
    id: id,
    conversationId: conversationId,
    senderId: senderId,
    content: content,
    type: _parseType(type),
    mediaUrl: mediaUrl,
    replyToId: replyToId,
    isDeleted: isDeleted,
    createdAt: DateTime.parse(createdAt),
  );

  static MessageType _parseType(String type) {
    switch (type) {
      case 'image':
        return MessageType.image;
      case 'video':
        return MessageType.video;
      case 'audio':
        return MessageType.audio;
      case 'file':
        return MessageType.file;
      default:
        return MessageType.text;
    }
  }
}
