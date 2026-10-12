class SettingsModel {
  String? contentPath;
  int? maxSizeGb;

  SettingsModel({
    required this.contentPath,
    this.maxSizeGb,
  });

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      contentPath: map['contentPath'] ?? '',
      maxSizeGb: map['maxSizeGb'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'contentPath': contentPath,
      'maxSizeGb': maxSizeGb,
    };
  }

  SettingsModel copyWith({
    String? contentPath,
  }) {
    return SettingsModel(
      contentPath: contentPath ?? this.contentPath,
      maxSizeGb: maxSizeGb,
    );
  }

  bool isInitialized() {
    return contentPath != null;
  }
}
