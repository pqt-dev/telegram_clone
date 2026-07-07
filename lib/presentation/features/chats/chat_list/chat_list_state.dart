import '../../../../domain/entities/conversation.dart';

sealed class ChatListState {
  const ChatListState();
}

final class ChatListInitial extends ChatListState {
  const ChatListInitial();
}

final class ChatListLoading extends ChatListState {
  const ChatListLoading();
}

final class ChatListLoaded extends ChatListState {
  final List<ConversationEntity> conversations;
  const ChatListLoaded(this.conversations);
}

final class ChatListError extends ChatListState {
  final String message;
  const ChatListError(this.message);
}
