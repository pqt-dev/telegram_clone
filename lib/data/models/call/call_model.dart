import '../../../domain/entities/call.dart';
import '../user/user_model.dart';

class CallModel {
  final String id;
  final UserModel caller;
  final UserModel receiver;
  final String type;
  final String status;
  final int duration;
  final String startedAt;
  final String? endedAt;

  const CallModel({
    required this.id,
    required this.caller,
    required this.receiver,
    required this.type,
    required this.status,
    this.duration = 0,
    required this.startedAt,
    this.endedAt,
  });

  factory CallModel.fromJson(Map<String, dynamic> json) {
    return CallModel(
      id: json['id'] as String,
      caller: UserModel.fromJson(json['caller'] as Map<String, dynamic>),
      receiver: UserModel.fromJson(json['receiver'] as Map<String, dynamic>),
      type: json['type'] as String,
      status: json['status'] as String,
      duration: json['duration'] as int? ?? 0,
      startedAt: json['started_at'] as String,
      endedAt: json['ended_at'] as String?,
    );
  }

  CallEntity toEntity() => CallEntity(
    id: id,
    caller: caller.toEntity(),
    receiver: receiver.toEntity(),
    type: type == 'video' ? CallType.video : CallType.voice,
    status: _parseStatus(status),
    durationSeconds: duration,
    startedAt: DateTime.parse(startedAt),
    endedAt: endedAt != null ? DateTime.tryParse(endedAt!) : null,
  );

  static CallStatus _parseStatus(String status) {
    switch (status) {
      case 'missed':
        return CallStatus.missed;
      case 'declined':
        return CallStatus.declined;
      default:
        return CallStatus.completed;
    }
  }
}
