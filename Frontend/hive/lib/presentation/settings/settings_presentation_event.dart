abstract class SettingsPresentationEvent {}

class SettingsToastPresentationEvent extends SettingsPresentationEvent {
  final String message;

  SettingsToastPresentationEvent({required this.message});
}
