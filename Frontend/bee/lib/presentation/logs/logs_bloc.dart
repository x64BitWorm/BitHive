import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import '../../services/log_service.dart';
import 'logs_event.dart';
import 'logs_state.dart';

class LogsBloc extends Bloc<LogsEvent, LogsState> {
  final LogService _logService = getIt<LogService>();

  LogsBloc() : super(LogsInitial()) {
    on<LoadLogs>(_onLoadLogs);
  }

  Future<void> _onLoadLogs(LoadLogs event, Emitter<LogsState> emit) async {
    emit(LogsLoading());
    try {
      final logs = await _logService.getLastLogs(200);
      emit(LogsLoaded(logs: logs));
    } catch (e) {
      emit(LogsError(message: e.toString()));
    }
  }
}
