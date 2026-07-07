import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/repositories/call/call_repository.dart';
import 'calls_state.dart';

@injectable
class CallsCubit extends Cubit<CallsState> {
  final CallRepository _repo;

  CallsCubit(this._repo) : super(const CallsInitial());

  Future<void> loadCalls() async {
    emit(const CallsLoading());
    try {
      final calls = await _repo.getCalls();
      emit(CallsLoaded(calls));
    } catch (e) {
      emit(CallsError(e.toString()));
    }
  }
}
