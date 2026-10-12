abstract class SettingsState {}

class SettingsInitState extends SettingsState {}

class SettingsLoadedState extends SettingsState {
  final String contentPath;
  final int? maxSizeGb;

  SettingsLoadedState({required this.contentPath, this.maxSizeGb});
}
