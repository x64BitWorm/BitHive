import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LogService {
  static const int maxLogLines = 300;
  static const int trimThreshold = 500;

  final String _logFile;
  final List<LogEntry> _logs = [];

  Future<void> _diskWrite = Future.value();

  static Future<LogService> init() async {
    final dir = await getApplicationDocumentsDirectory();
    final logFile = p.join(dir.path, 'logs.json');
    final service = LogService._(logFile);
    await service._loadLogs();
    return service;
  }

  LogService._(this._logFile);

  Future<void> log(String message) async {
    final entry = LogEntry(
      timestamp: DateTime.now(),
      message: message,
    );

    final entryStr = jsonEncode(entry.toJson());

    _diskWrite = _diskWrite.then((_) => _writeEntry(entry, entryStr));
    await _diskWrite;
  }

  Future<void> _writeEntry(LogEntry entry, String entryStr) async {
    _logs.add(entry);

    try {
      await File(_logFile).writeAsString(
        '$entryStr\n',
        mode: FileMode.append,
        flush: true,
      );
    } catch (_) {
      // logging must never crash the app
    }

    await _trimLogs();
  }

  Future<void> _loadLogs() async {
    try {
      final file = File(_logFile);
      if (!await file.exists()) return;

      final lines = await file.readAsLines();
      for (final line in lines) {
        if (line.trim().isEmpty) continue;
        try {
          _logs.add(LogEntry.fromJson(jsonDecode(line) as Map<String, dynamic>));
        } catch (_) {
          // damaged line — skip
        }
      }
    } catch (_) {
      // unreadable log file — start with an empty history
      _logs.clear();
    }

    await _trimLogs();
  }

  Future<void> _trimLogs() async {
    if (_logs.length <= trimThreshold) return;

    _logs.removeRange(0, _logs.length - maxLogLines);

    final buffer = StringBuffer();
    for (final entry in _logs) {
      buffer.writeln(jsonEncode(entry.toJson()));
    }

    try {
      await File(_logFile).writeAsString(buffer.toString(), flush: true);
    } catch (_) {
      // trim failure is not fatal — retried on next threshold crossing
    }
  }

  Future<List<LogEntry>> getLastLogs(int count) async {
    if (count <= 0) return [];

    return List.unmodifiable(_logs.reversed.take(count));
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
