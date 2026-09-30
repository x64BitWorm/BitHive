import 'package:bit_hive/services/bridge_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';

import '../../main.dart';
import '../../models/bridge_models.dart';
import '../../models/device_settings.dart';
import '../../models/device_short_info.dart';
import '../../services/storage_service.dart';
import '../../utils/datetime.dart';
import 'device_settings_event.dart';
import 'device_settings_presentation_event.dart';
import 'device_settings_state.dart';

class DeviceSettingsBloc extends Bloc<DeviceSettingsEvent, DeviceSettingsState>
    with BlocPresentationMixin<DeviceSettingsState, DeviceSettingsPresentationEvent>{
  final BridgeService bridgeService = getIt<BridgeService>();
  final StorageService storageService = getIt<StorageService>();

  int? _currentDeviceId;
  String? _currentRootFolder;
  HiveDevice? _device;
  BackupSettings? _settings;

  DeviceSettingsBloc() : super(DeviceSettingsInitialState()) {
    on<DeviceSettingsInitEvent>((event, emit) async {
      emit(DeviceSettingsLoadingState());

      final listResult = bridgeService.hiveListDevices();
      final device = listResult.devices.cast<HiveDevice?>().firstWhere(
        (d) => d?.id == event.deviceId,
        orElse: () => null,
      );

      if (device == null) {
        emit(DeviceSettingsInitialState());
        return;
      }

      _device = device;
      _settings = device.parsedBackupSettings;
      _currentDeviceId = device.id;
      _currentRootFolder = _settings?.rootFolder ?? device.name;

      final allLocations = <FolderBinding>[
        FolderBinding(id: 1, dir: 'Photos', type: 'internal-photos'),
        FolderBinding(id: 2, dir: 'Documents', type: 'internal-documents'),
        FolderBinding(id: 3, dir: 'Downloads', type: 'internal-downloads'),
      ];

      final selectedFolders = allLocations
          .where((f) => _settings?.backupPaths.any((p) => p.type == f.type) ?? false)
          .toList();

      emit(DeviceSettingsDisplayState(
        settings: DeviceSettings(
          rootFolder: _settings?.rootFolder ?? "empty",
          backupPeriod: _settings?.backupPeriod ?? 604800000000000,
          locations: allLocations,
        ),
        deviceInfo: DeviceShortInfo(
          name: device.name,
          id: device.id,
          lastConnect: diffFromNow(device.lastUploadedAt),
          firstConnect: device.createdAt.toString(),
          permissions: device.permissions,
        ),
        selectedFolders: selectedFolders,
      ));
    });

    on<DeviceSettingsSaveEvent>((event, emit) async {
      final deviceId = _currentDeviceId;
      if (deviceId == null) {
        emit(DeviceSettingsInitialState());
        return;
      }

      if (event.name.trim().isEmpty) {
        emitPresentation(DeviceSettingsToastPresentationEvent(message: 'Device name cannot be empty'));
        return;
      }

      final rootFolder = _currentRootFolder ?? '';

      final backupSettings = BackupSettings(
        rootFolder: rootFolder,
        backupPeriod: event.backupPeriod,
        backupPaths: event.locations.map((f) => BackupPath(
          dir: f.dir,
          type: f.type,
          value: f.value ?? '',
        )).toList(),
      );

      bridgeService.hiveUpdateDeviceSettings(
        HiveUpdateDeviceSettingsIn(
          id: deviceId,
          settings: backupSettings,
          name: event.name,
          permissions: event.permissions,
        ),
      );
      emit(DeviceSettingsSavedState());
    });

    on<DeviceSettingsKickEvent>((event, emit) async {
      final deviceId = _currentDeviceId;
      if (deviceId == null) {
        return;
      }
      final error = bridgeService.hiveSignoutDevice(HiveSignoutDeviceIn(id: deviceId));
      if (error != null) {
        emitPresentation(DeviceSettingsToastPresentationEvent(message: error));
        return;
      }
      emit(DeviceSettingsKickedState());
    });

    on<DeviceSettingsChangeHiveFolderEvent>((event, emit) async {
      final currentDeviceId = _currentDeviceId;
      final device = _device;
      final settings = _settings;
      if (currentDeviceId == null || settings == null || device == null) {
        return;
      }

      var folder = await storageService.selectContentRootFolder();
      if (folder == null) {
        emitPresentation(DeviceSettingsToastPresentationEvent(message: 'Selected folder has to be within content root folder'));
        return;
      }

      bridgeService.hiveUpdateDeviceSettings(
        HiveUpdateDeviceSettingsIn(
          id: currentDeviceId,
          settings: BackupSettings(
              rootFolder: folder,
              backupPeriod: settings.backupPeriod,
              backupPaths: settings.backupPaths,
          ),
          name: device.name,
          permissions: device.permissions,
        ),
      );
      add(DeviceSettingsInitEvent(deviceId: currentDeviceId));
    });
  }
}
