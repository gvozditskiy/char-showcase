import 'package:bloc/bloc.dart';

import '../logger/logger.dart';

mixin SafeCubit<State> on Cubit<State> {
  void safeEmit(State state, {Logger? logger}) {
    if (isClosed) {
      logger?.w(
        '[$runtimeType] Attempted to emit state after close. '
        'State: $state',
      );
      return;
    }
    emit(state);
  }
}
