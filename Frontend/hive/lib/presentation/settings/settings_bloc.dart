import 'dart:io';

import 'package:bit_hive/services/settings_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_app/restart_app.dart';

import '../../main.dart';
import '../../models/settings_model.dart';
import '../../services/bridge_service.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsService settingsService = getIt<SettingsService>();
  final BridgeService bridgeService = getIt<BridgeService>();

  SettingsBloc() : super(SettingsInitState()) {
    on<SettingsInitEvent>((event, emit) async {
      var settings = await settingsService.getSettings();
      emit(SettingsLoadedState(
        contentPath: settings.contentPath!,
        maxSizeGb: settings.maxSizeGb,
      ));
    });

    on<SettingsSaveAndRestartEvent>((event, emit) async {
      if (event.contentPath == null || !await Directory(event.contentPath!).exists()) {
        return;
      }

      await settingsService.setSettings(SettingsModel(
        contentPath: event.contentPath,
        maxSizeGb: event.maxSizeGb,
      ));
      await Restart.restartApp();
    });

    on<SettingsResetHiveEvent>((event, emit) async {
      final err = bridgeService.hiveStop();
      if (err != null) {
        return;
      }

      await settingsService.resetHive();
      await Restart.restartApp();
    });
  }
}
