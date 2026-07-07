import '../../entities/call.dart';

abstract class CallRepository {
  Future<List<CallEntity>> getCalls();
  Future<CallEntity> logCall({
    required String receiverId,
    required CallType type,
    required CallStatus status,
    int durationSeconds = 0,
  });
}
