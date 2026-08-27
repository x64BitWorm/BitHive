import 'package:bit_hive/services/log_service.dart';

abstract class LogsState {}

class LogsInitial extends LogsState {}

class LogsLoading extends LogsState {}

class LogsLoaded extends LogsState {
  final List<LogEntry> logs;

  LogsLoaded({required this.logs});
}

class LogsError extends LogsState {
  final String message;

  LogsError({required this.message});
}
