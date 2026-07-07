import '../../entities/conversation.dart';
import '../../entities/message.dart';

abstract class ChatRepository {
  Future<List<ConversationEntity>> getConversations();
  Stream<List<ConversationEntity>> watchConversations();

  Future<List<MessageEntity>> getMessages(String conversationId);
  Stream<List<MessageEntity>> watchMessages(String conversationId);

  Future<MessageEntity> sendMessage({
    required String conversationId,
    required String content,
    MessageType type = MessageType.text,
    String? mediaUrl,
    String? replyToId,
  });

  Future<ConversationEntity> createDirectConversation(String otherUserId);
  Future<void> markMessagesRead(String conversationId);
  Future<Set<String>> getReadMessageIds(String conversationId);
}
