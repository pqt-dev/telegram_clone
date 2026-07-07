import '../../../domain/entities/call.dart';

sealed class CallsState {
  const CallsState();
}

final class CallsInitial extends CallsState {
  const CallsInitial();
}

final class CallsLoading extends CallsState {
  const CallsLoading();
}

final class CallsLoaded extends CallsState {
  final List<CallEntity> calls;
  const CallsLoaded(this.calls);
}

final class CallsError extends CallsState {
  final String message;
  const CallsError(this.message);
}
