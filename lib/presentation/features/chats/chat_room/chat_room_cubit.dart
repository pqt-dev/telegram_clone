import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain/entities/message.dart';
import '../../../../domain/repositories/chat/chat_repository.dart';
import 'chat_room_state.dart';

@injectable
class ChatRoomCubit extends Cubit<ChatRoomState> {
  final ChatRepository _repo;
  StreamSubscription? _sub;

  ChatRoomCubit(this._repo) : super(const ChatRoomInitial());

  void loadMessages(String conversationId) {
    emit(const ChatRoomLoading());
    _sub?.cancel();
    _sub = _repo.watchMessages(conversationId).listen(
      (messages) async {
        final readIds = await _repo.getReadMessageIds(conversationId);
        final current = state;
        final sending =
            current is ChatRoomLoaded ? current.isSending : false;
        emit(ChatRoomLoaded(messages, readMessageIds: readIds, isSending: sending));
      },
      onError: (e) => emit(ChatRoomError(e.toString())),
    );
    _repo.markMessagesRead(conversationId);
  }

  Future<void> sendMessage({
    required String conversationId,
    required String content,
  }) async {
    if (content.trim().isEmpty) return;
    final current = state;
    final messages =
        current is ChatRoomLoaded ? current.messages : <MessageEntity>[];
    final readIds =
        current is ChatRoomLoaded ? current.readMessageIds : const <String>{};
    emit(ChatRoomLoaded(messages, readMessageIds: readIds, isSending: true));
    try {
      await _repo.sendMessage(
        conversationId: conversationId,
        content: content.trim(),
      );
    } catch (e) {
      emit(ChatRoomError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
