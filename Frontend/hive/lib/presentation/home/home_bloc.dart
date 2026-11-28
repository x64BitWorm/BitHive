import 'package:bit_hive/services/bridge_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:collection/collection.dart';

import '../../main.dart';
import '../../models/device_short_info.dart';
import '../../services/settings_service.dart';
import '../../services/storage_service.dart';
import '../../utils/datetime.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final BridgeService bridgeService = getIt<BridgeService>();
  final StorageService storageService = getIt<StorageService>();
  final SettingsService settingsService = getIt<SettingsService>();

  HomeBloc() : super(HomeInitialState(
      devices: List.empty(),
      sizeGb: 0,
      filesCount: 0,
      isWritable: false,
  )) {
    on<HomeStartEvent>((context, emit) async {
      final started = await bridgeService.hiveEnsureStarted();
      if (started.error != null) {
        emit(HomeErrorState(
          errorMessage: started.error!,
          isStartFailure: started.startFailed,
        ));
        return;
      }

      final listResult = bridgeService.hiveListDevices();
      final storageStatus = await storageService.getStatus();
      final isWritable = bridgeService.hiveEnsureIsWritable();
      emit(HomeInitialState(
        devices: listResult.devices.sortedBy((it) => it.name).map((it) {
          return DeviceShortInfo(
            name: it.name,
            id: it.id,
            lastConnect: diffFromNow(it.lastUploadedAt),
            firstConnect: it.createdAt.toString(),
            permissions: it.permissions,
          );
        }).toList(),
        sizeGb: storageStatus?.sizeGb ?? 0,
        filesCount: storageStatus?.filesCount ?? 0,
        isWritable: isWritable,
      ));
    });

    on<HomeHiveFolderEvent>((context, emit) async {
      await storageService.openContentFolderInExplorer();
    });

    on<HomeAddDeviceEvent>((context, emit) async {
      emit(HomeAddDeviceState());
    });
  }
}
