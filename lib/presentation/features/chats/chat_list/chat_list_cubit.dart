import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain/repositories/chat/chat_repository.dart';
import 'chat_list_state.dart';

@injectable
class ChatListCubit extends Cubit<ChatListState> {
  final ChatRepository _repo;
  StreamSubscription? _sub;

  ChatListCubit(this._repo) : super(const ChatListInitial());

  void loadConversations() {
    emit(const ChatListLoading());
    _sub?.cancel();
    _sub = _repo.watchConversations().listen(
      (list) => emit(ChatListLoaded(list)),
      onError: (e) => emit(ChatListError(e.toString())),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
