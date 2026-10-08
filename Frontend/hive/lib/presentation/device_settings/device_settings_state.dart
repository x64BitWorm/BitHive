import '../../models/device_settings.dart';
import '../../models/device_short_info.dart';

abstract class DeviceSettingsState {}

class DeviceSettingsInitialState extends DeviceSettingsState {}

class DeviceSettingsLoadingState extends DeviceSettingsState {}

class DeviceSettingsDisplayState extends DeviceSettingsState {
  final DeviceSettings settings;
  final DeviceShortInfo deviceInfo;

  DeviceSettingsDisplayState({
    required this.settings,
    required this.deviceInfo,
  });
}

class DeviceSettingsSavedState extends DeviceSettingsState {}

class DeviceSettingsKickedState extends DeviceSettingsState {}
