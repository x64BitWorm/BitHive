class LastSyncModel {
  final int totalBackupFiles;
  final int totalBackupBytes;
  final DateTime lastSyncDate;

  LastSyncModel({
    required this.totalBackupFiles,
    required this.totalBackupBytes,
    required this.lastSyncDate,
  });

  factory LastSyncModel.fromJson(Map<String, dynamic> json) {
    return LastSyncModel(
      totalBackupFiles: json['totalBackupFiles'] as int,
      totalBackupBytes: json['totalBackupBytes'] as int,
      lastSyncDate: DateTime.parse(json['lastSyncDate'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'totalBackupFiles': totalBackupFiles,
    'totalBackupBytes': totalBackupBytes,
    'lastSyncDate': lastSyncDate.toIso8601String(),
  };

  LastSyncModel copyWith({
    int? totalBackupFiles,
    int? totalBackupBytes,
    DateTime? lastSyncDate,
  }) {
    return LastSyncModel(
      totalBackupFiles: totalBackupFiles ?? this.totalBackupFiles,
      totalBackupBytes: totalBackupBytes ?? this.totalBackupBytes,
      lastSyncDate: lastSyncDate ?? this.lastSyncDate,
    );
  }
}
