abstract class DeviceSettingsPresentationEvent {}

class DeviceSettingsToastPresentationEvent extends DeviceSettingsPresentationEvent {
  final String message;

  DeviceSettingsToastPresentationEvent({required this.message});
}
