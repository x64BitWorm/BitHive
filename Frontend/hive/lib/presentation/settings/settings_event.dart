abstract class SettingsEvent {}

class SettingsInitEvent extends SettingsEvent {}

class SettingsSaveAndRestartEvent extends SettingsEvent {
  String? contentPath;

  SettingsSaveAndRestartEvent({
    required this.contentPath,
  });
}
