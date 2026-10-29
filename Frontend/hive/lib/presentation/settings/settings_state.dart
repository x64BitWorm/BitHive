abstract class SettingsState {}

class SettingsInitState extends SettingsState {}

class SettingsLoadedState extends SettingsState {
  final String contentPath;
  final String backupContentPath;
  final int? maxSizeGb;

  SettingsLoadedState({required this.contentPath, required this.backupContentPath, this.maxSizeGb});
}
