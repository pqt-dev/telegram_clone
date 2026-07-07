enum MessageType { text, image, video, audio, file }

class MessageEntity {
  final String id;
  final String conversationId;
  final String senderId;
  final String? content;
  final MessageType type;
  final String? mediaUrl;
  final String? replyToId;
  final bool isDeleted;
  final DateTime createdAt;

  const MessageEntity({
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

  bool get isText => type == MessageType.text;
  bool get isMedia =>
      type == MessageType.image ||
      type == MessageType.video ||
      type == MessageType.audio;
}
