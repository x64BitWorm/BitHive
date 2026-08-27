import 'package:bit_hive/services/bridge_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import '../../models/bridge_models.dart';
import '../../models/device_settings.dart';
import '../../models/device_short_info.dart';
import '../../utils/datetime.dart';
import 'device_settings_event.dart';
import 'device_settings_state.dart';

class DeviceSettingsBloc extends Bloc<DeviceSettingsEvent, DeviceSettingsState> {
  final BridgeService bridgeService = getIt<BridgeService>();

  int? _currentDeviceId;
  String? _currentRootFolder;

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

      final parsed = device.parsedBackupSettings;
      _currentDeviceId = device.id;
      _currentRootFolder = device.name;

      final allLocations = <FolderBinding>[
        FolderBinding(id: 1, dir: 'Photos', type: 'internal-photos'),
        FolderBinding(id: 2, dir: 'Documents', type: 'internal-documents'),
        FolderBinding(id: 3, dir: 'Downloads', type: 'internal-downloads'),
      ];

      final selectedFolders = allLocations
          .where((f) => parsed?.backupPaths.any((p) => p.type == f.type) ?? false)
          .toList();

      emit(DeviceSettingsDisplayState(
        settings: DeviceSettings(
          backupPeriod: parsed?.backupPeriod ?? 604800000000000,
          locations: allLocations,
        ),
        deviceInfo: DeviceShortInfo(
          label: device.name,
          id: device.id,
          lastConnect: diffFromNow(device.lastUploadedAt),
          firstConnect: device.createdAt.toString(),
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
        ),
      );
      emit(DeviceSettingsSavedState());
    });

    on<DeviceSettingsKickEvent>((event, emit) async {
      // TODO: kick device via bridge service
      emit(DeviceSettingsKickedState());
    });
  }
}
