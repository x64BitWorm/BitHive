import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LogService {
  static const int maxLogLines = 300;

  final List<LogEntry> _logs;
  final File _logFile;

  static Future<LogService> init() async {
    final dir = await getApplicationDocumentsDirectory();
    final logFile = File(p.join(dir.path, 'logs.json'));
    final logs = await _loadLogsFromFile(logFile);
    return LogService._(logs, logFile);
  }

  LogService._(this._logs, this._logFile);

  Future<void> log(String message) async {
    final entry = LogEntry(
      timestamp: DateTime.now(),
      message: message,
    );

    _logs.add(entry);
    _trimLogs();
    await _saveLogsToFile();
  }

  void _trimLogs() {
    if (_logs.length > maxLogLines) {
      _logs.removeRange(0, _logs.length - maxLogLines);
    }
  }

  Future<List<LogEntry>> getLastLogs(int count) async {
    if (count <= 0) return [];

    return List.unmodifiable(_logs.reversed.take(count));
  }

  static Future<List<LogEntry>> _loadLogsFromFile(File logFile) async {
    if (!await logFile.exists()) {
      await logFile.create();
      return <LogEntry>[];
    }

    try {
      final content = await logFile.readAsString();
      if (content.isNotEmpty) {
        final List<dynamic> jsonList = jsonDecode(content);
        final logs = jsonList.map((json) => LogEntry.fromJson(json)).toList();
        if (logs.length > maxLogLines) {
          logs.removeRange(0, logs.length - maxLogLines);
        }
        return logs;
      }
    } catch (e) { /* skip */ }

    return <LogEntry>[];
  }

  Future<void> _saveLogsToFile() async {
    final jsonList = _logs.map((entry) => entry.toJson()).toList();
    await _logFile.writeAsString(jsonEncode(jsonList));
  }
}

class LogEntry {
  final DateTime timestamp;
  final String message;

  LogEntry({
    required this.timestamp,
    required this.message,
  });

  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.toIso8601String(),
    'message': message,
  };

  factory LogEntry.fromJson(Map<String, dynamic> json) => LogEntry(
    timestamp: DateTime.parse(json['timestamp']),
    message: json['message'],
  );

  @override
  String toString() => '[$timestamp] $message';
}
