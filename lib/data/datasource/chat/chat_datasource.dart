import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/conversation/conversation_model.dart';
import '../../models/message/message_model.dart';

@lazySingleton
class ChatDatasource {
  final SupabaseClient _client;

  ChatDatasource(this._client);

  String get _userId => _client.auth.currentUser!.id;

  Future<List<ConversationModel>> getConversations() async {
    final data = await _client
        .from('conversations')
        .select('''
          *,
          conversation_members!inner(
            profiles(*)
          )
        ''')
        .order('last_message_at', ascending: false);

    return data.map(ConversationModel.fromJson).toList();
  }

  Stream<List<ConversationModel>> watchConversations() {
    // supabase_flutter's .stream() only emits raw `conversations` rows and
    // does not support embedded resources (conversation_members/profiles),
    // so each change refetches the fully joined list via getConversations().
    return _client
        .from('conversations')
        .stream(primaryKey: ['id'])
        .order('last_message_at', ascending: false)
        .asyncMap((_) => getConversations());
  }

  Future<List<MessageModel>> getMessages(String conversationId) async {
    final data = await _client
        .from('messages')
        .select()
        .eq('conversation_id', conversationId)
        .eq('is_deleted', false)
        .order('created_at', ascending: true);

    return data.map(MessageModel.fromJson).toList();
  }

  Stream<List<MessageModel>> watchMessages(String conversationId) {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true)
        .map(
          (list) => list
              .where((e) => e['is_deleted'] != true)
              .map(MessageModel.fromJson)
              .toList(),
        );
  }

  Future<MessageModel> sendMessage({
    required String conversationId,
    required String content,
    String type = 'text',
    String? mediaUrl,
    String? replyToId,
  }) async {
    final payload = <String, Object?>{
      'conversation_id': conversationId,
      'sender_id': _userId,
      'content': content,
      'type': type,
      'media_url': mediaUrl,
      'reply_to_id': replyToId,
    };

    final data = await _client
        .from('messages')
        .insert(payload)
        .select()
        .single();

    return MessageModel.fromJson(data);
  }

  Future<ConversationModel> createDirectConversation(
    String otherUserId,
  ) async {
    // Uses SECURITY DEFINER RPC — prevents IDOR where client could
    // add itself to arbitrary conversations via direct INSERT.
    final convId = await _client.rpc(
      'create_direct_conversation',
      params: {'other_user_id': otherUserId},
    ) as String;

    final full = await _client
        .from('conversations')
        .select('*, conversation_members!inner(profiles(*))')
        .eq('id', convId)
        .single();

    return ConversationModel.fromJson(full);
  }

  Future<Set<String>> getReadMessageIds(String conversationId) async {
    // Returns IDs of messages I sent that have been read by at least one other user.
    final data = await _client
        .from('message_reads')
        .select('message_id, messages!inner(conversation_id, sender_id)')
        .eq('messages.conversation_id', conversationId)
        .eq('messages.sender_id', _userId)
        .neq('user_id', _userId);

    return data.map((e) => e['message_id'] as String).toSet();
  }

  Future<void> markMessagesRead(String conversationId) async {
    final unread = await _client
        .from('messages')
        .select('id')
        .eq('conversation_id', conversationId)
        .neq('sender_id', _userId);

    if (unread.isEmpty) return;

    final inserts = unread
        .map((m) => {'message_id': m['id'] as String, 'user_id': _userId})
        .toList();
    await _client.from('message_reads').upsert(inserts);
  }
}
