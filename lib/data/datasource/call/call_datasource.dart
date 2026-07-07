import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../domain/entities/call.dart';
import '../../models/call/call_model.dart';

@lazySingleton
class CallDatasource {
  final SupabaseClient _client;

  CallDatasource(this._client);

  String get _userId => _client.auth.currentUser!.id;

  Future<List<CallModel>> getCalls() async {
    final data = await _client
        .from('calls')
        .select('''
          *,
          caller:profiles!caller_id(*),
          receiver:profiles!receiver_id(*)
        ''')
        .or('caller_id.eq.$_userId,receiver_id.eq.$_userId')
        .order('started_at', ascending: false);

    return data.map(CallModel.fromJson).toList();
  }

  Future<CallModel> logCall({
    required String receiverId,
    required CallType type,
    required CallStatus status,
    int durationSeconds = 0,
  }) async {
    final data = await _client
        .from('calls')
        .insert({
          'caller_id': _userId,
          'receiver_id': receiverId,
          'type': type.name,
          'status': status.name,
          'duration': durationSeconds,
          'ended_at': DateTime.now().toIso8601String(),
        })
        .select('''
          *,
          caller:profiles!caller_id(*),
          receiver:profiles!receiver_id(*)
        ''')
        .single();

    return CallModel.fromJson(data);
  }
}
