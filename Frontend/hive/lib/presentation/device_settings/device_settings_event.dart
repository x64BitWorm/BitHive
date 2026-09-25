import '../../models/device_settings.dart';

abstract class DeviceSettingsEvent {}

class DeviceSettingsInitEvent extends DeviceSettingsEvent {
  final int deviceId;

  DeviceSettingsInitEvent({required this.deviceId});
}

class DeviceSettingsSaveEvent extends DeviceSettingsEvent {
  final List<FolderBinding> locations;
  final int backupPeriod;

  DeviceSettingsSaveEvent({
    required this.locations,
    required this.backupPeriod,
  });
}

class DeviceSettingsKickEvent extends DeviceSettingsEvent {}

class DeviceSettingsChangeHiveFolderEvent extends DeviceSettingsEvent {}
