abstract class SettingsState {}

class SettingsInitState extends SettingsState {}

class SettingsLoadedState extends SettingsState {
  final String contentPath;

  SettingsLoadedState({required this.contentPath});
}
