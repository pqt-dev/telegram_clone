import '../../../../domain/entities/message.dart';

sealed class ChatRoomState {
  const ChatRoomState();
}

final class ChatRoomInitial extends ChatRoomState {
  const ChatRoomInitial();
}

final class ChatRoomLoading extends ChatRoomState {
  const ChatRoomLoading();
}

final class ChatRoomLoaded extends ChatRoomState {
  final List<MessageEntity> messages;
  final Set<String> readMessageIds;
  final bool isSending;
  const ChatRoomLoaded(
    this.messages, {
    this.readMessageIds = const {},
    this.isSending = false,
  });
}

final class ChatRoomError extends ChatRoomState {
  final String message;
  const ChatRoomError(this.message);
}
