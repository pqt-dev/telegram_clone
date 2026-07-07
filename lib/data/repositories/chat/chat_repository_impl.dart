import 'package:injectable/injectable.dart';

import '../../../domain/entities/conversation.dart';
import '../../../domain/entities/message.dart';
import '../../../domain/repositories/chat/chat_repository.dart';
import '../../datasource/chat/chat_datasource.dart';

@LazySingleton(as: ChatRepository)
class ChatRepositoryImpl implements ChatRepository {
  final ChatDatasource _datasource;

  ChatRepositoryImpl(this._datasource);

  @override
  Future<List<ConversationEntity>> getConversations() async {
    final models = await _datasource.getConversations();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Stream<List<ConversationEntity>> watchConversations() {
    return _datasource
        .watchConversations()
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Future<List<MessageEntity>> getMessages(String conversationId) async {
    final models = await _datasource.getMessages(conversationId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Stream<List<MessageEntity>> watchMessages(String conversationId) {
    return _datasource
        .watchMessages(conversationId)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Future<MessageEntity> sendMessage({
    required String conversationId,
    required String content,
    MessageType type = MessageType.text,
    String? mediaUrl,
    String? replyToId,
  }) async {
    final model = await _datasource.sendMessage(
      conversationId: conversationId,
      content: content,
      type: type.name,
      mediaUrl: mediaUrl,
      replyToId: replyToId,
    );
    return model.toEntity();
  }

  @override
  Future<ConversationEntity> createDirectConversation(
    String otherUserId,
  ) async {
    final model = await _datasource.createDirectConversation(otherUserId);
    return model.toEntity();
  }

  @override
  Future<void> markMessagesRead(String conversationId) =>
      _datasource.markMessagesRead(conversationId);

  @override
  Future<Set<String>> getReadMessageIds(String conversationId) =>
      _datasource.getReadMessageIds(conversationId);
}
