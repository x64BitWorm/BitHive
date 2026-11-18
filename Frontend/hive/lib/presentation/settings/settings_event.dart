abstract class SettingsEvent {}

class SettingsInitEvent extends SettingsEvent {}

class SettingsSaveAndRestartEvent extends SettingsEvent {
  String? contentPath;
  String? backupContentPath;
  int? maxSizeGb;

  SettingsSaveAndRestartEvent({
    required this.contentPath,
    required this.backupContentPath,
    required this.maxSizeGb,
  });
}

class SettingsCleanHiveEvent extends SettingsEvent {}

class SettingsResetHiveEvent extends SettingsEvent {}
