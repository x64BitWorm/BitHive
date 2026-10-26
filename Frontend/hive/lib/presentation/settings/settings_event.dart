abstract class SettingsEvent {}

class SettingsInitEvent extends SettingsEvent {}

class SettingsSaveAndRestartEvent extends SettingsEvent {
  String? contentPath;
  int? maxSizeGb;

  SettingsSaveAndRestartEvent({
    required this.contentPath,
    required this.maxSizeGb,
  });
}

class SettingsResetHiveEvent extends SettingsEvent {}
