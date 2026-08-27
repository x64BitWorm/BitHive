class SettingsModel {
  bool? hiveSetUp;

  SettingsModel({
    required this.hiveSetUp,
  });

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      hiveSetUp: map['hiveSetUp'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hiveSetUp': hiveSetUp,
    };
  }

  SettingsModel copyWith({
    String? contentPath,
  }) {
    return SettingsModel(
      hiveSetUp: hiveSetUp ?? this.hiveSetUp,
    );
  }

  bool isInitialized() {
    return hiveSetUp == true;
  }
}

class WorkerSetting {
  final int syncPeriodDays;
  final DateTime syncLastDate;

  WorkerSetting({
    required this.syncPeriodDays,
    required this.syncLastDate,
  });

  Map<String, dynamic> toJson() => {
    'syncPeriodDays': syncPeriodDays,
    'syncLastDate': syncLastDate.toIso8601String(),
  };

  factory WorkerSetting.fromJson(Map<String, dynamic> json) {
    return WorkerSetting(
      syncPeriodDays: json['syncPeriodDays'] as int,
      syncLastDate: DateTime.parse(json['syncLastDate'] as String),
    );
  }
}
