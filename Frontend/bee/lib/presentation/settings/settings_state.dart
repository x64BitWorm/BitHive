class SettingsState {
  final bool backgroundSync;
  final bool reminderNotifications;
  final bool usesEncryption;

  SettingsState({
    required this.backgroundSync,
    required this.reminderNotifications,
    required this.usesEncryption,
  });
}
