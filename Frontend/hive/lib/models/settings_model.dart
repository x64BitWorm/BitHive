class SettingsModel {
  String? contentPath;
  String? backupContentPath;
  int? maxSizeGb;

  SettingsModel({
    required this.contentPath,
    required this.backupContentPath,
    this.maxSizeGb,
  });

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      contentPath: map['contentPath'] ?? '',
      backupContentPath: map['backupContentPath'] ?? '',
      maxSizeGb: map['maxSizeGb'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'contentPath': contentPath,
      'backupContentPath': backupContentPath,
      'maxSizeGb': maxSizeGb,
    };
  }

  SettingsModel copyWith({
    String? contentPath,
    String? backupContentPath,
  }) {
    return SettingsModel(
      contentPath: contentPath ?? this.contentPath,
      backupContentPath: backupContentPath ?? this.backupContentPath,
      maxSizeGb: maxSizeGb,
    );
  }

  bool isInitialized() {
    return contentPath != null;
  }
}
