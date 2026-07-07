import 'user.dart';

enum CallType { voice, video }

enum CallStatus { missed, declined, completed }

class CallEntity {
  final String id;
  final UserEntity caller;
  final UserEntity receiver;
  final CallType type;
  final CallStatus status;
  final int durationSeconds;
  final DateTime startedAt;
  final DateTime? endedAt;

  const CallEntity({
    required this.id,
    required this.caller,
    required this.receiver,
    required this.type,
    required this.status,
    this.durationSeconds = 0,
    required this.startedAt,
    this.endedAt,
  });

  bool isOutgoing(String currentUserId) => caller.id == currentUserId;

  String formattedDuration() {
    if (durationSeconds == 0) return '';
    final m = durationSeconds ~/ 60;
    final s = durationSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
