import 'package:bit_hive/services/bridge_service.dart';
import 'package:bit_hive/services/settings_service.dart';
import 'package:bit_hive/services/worker_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsService settingsService = getIt<SettingsService>();
  final BridgeService bridgeService = getIt<BridgeService>();
  final WorkerService workerService = getIt<WorkerService>();

  SettingsBloc() : super(SettingsState(backgroundSync: false)) {
    on<SettingsOpenedEvent>((event, emit) async {
      emit(SettingsState(
          backgroundSync: await workerService.getWorkerEnabled()
      ));
    });

    on<SettingsLeaveHiveEvent>((event, emit) async {
      if (bridgeService.beeStop() == null) {
        await settingsService.leaveHive();
        await SystemNavigator.pop();
      }
    });

    on<SettingsBackgroundSyncChangedEvent>((event, emit) async {
      await workerService.setWorkerEnabled(event.enabled);
      add(SettingsOpenedEvent());
    });
  }
}
