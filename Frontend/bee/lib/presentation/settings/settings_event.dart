abstract class SettingsEvent {}

class SettingsOpenedEvent extends SettingsEvent {}

class SettingsLeaveHiveEvent extends SettingsEvent {}

class SettingsBackgroundSyncChangedEvent extends SettingsEvent {
  final bool enabled;

  SettingsBackgroundSyncChangedEvent({
    required this.enabled,
  });
}
