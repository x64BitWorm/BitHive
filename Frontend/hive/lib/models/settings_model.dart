class SettingsModel {
  String? contentPath;

  SettingsModel({
    required this.contentPath,
  });

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      contentPath: map['contentPath'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'contentPath': contentPath,
    };
  }

  SettingsModel copyWith({
    String? contentPath,
  }) {
    return SettingsModel(
      contentPath: contentPath ?? this.contentPath,
    );
  }

  bool isInitialized() {
    return contentPath != null;
  }
}
