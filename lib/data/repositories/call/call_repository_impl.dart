import 'package:injectable/injectable.dart';

import '../../../domain/entities/call.dart';
import '../../../domain/repositories/call/call_repository.dart';
import '../../datasource/call/call_datasource.dart';

@LazySingleton(as: CallRepository)
class CallRepositoryImpl implements CallRepository {
  final CallDatasource _datasource;

  CallRepositoryImpl(this._datasource);

  @override
  Future<List<CallEntity>> getCalls() async {
    final models = await _datasource.getCalls();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<CallEntity> logCall({
    required String receiverId,
    required CallType type,
    required CallStatus status,
    int durationSeconds = 0,
  }) async {
    final model = await _datasource.logCall(
      receiverId: receiverId,
      type: type,
      status: status,
      durationSeconds: durationSeconds,
    );
    return model.toEntity();
  }
}
