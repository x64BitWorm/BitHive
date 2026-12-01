import 'dart:io';
import 'dart:math';

import 'package:bit_hive/l10n/l10n.dart';
import 'package:bit_hive/presentation/settings/settings_presentation_event.dart';
import 'package:bit_hive/services/settings_service.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_app/restart_app.dart';

import '../../main.dart';
import '../../models/bridge_models.dart';
import '../../models/settings_model.dart';
import '../../services/bridge_service.dart';
import '../../utils/files.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState>
    with BlocPresentationMixin<SettingsState, SettingsPresentationEvent>{
  final SettingsService settingsService = getIt<SettingsService>();
  final BridgeService bridgeService = getIt<BridgeService>();

  SettingsBloc() : super(SettingsInitState()) {
    on<SettingsInitEvent>((event, emit) async {
      var settings = await settingsService.getSettings();
      emit(SettingsLoadedState(
        contentPath: settings.contentPath!,
        backupContentPath: settings.backupContentPath!,
        maxSizeGb: settings.maxSizeGb,
      ));
    });

    on<SettingsSaveAndRestartEvent>((event, emit) async {
      if (event.contentPath == null || !await Directory(event.contentPath!).exists()) {
        return;
      }

      if (event.backupContentPath != "" &&
          (!await Directory(event.backupContentPath!).exists() ||
              isFolderInside(event.contentPath!, event.backupContentPath!) ||
              isFolderInside(event.backupContentPath!, event.contentPath!))) {
        return;
      }

      await settingsService.setSettings(SettingsModel(
        contentPath: event.contentPath,
        backupContentPath: event.backupContentPath,
        maxSizeGb: event.maxSizeGb,
      ));
      await Restart.restartApp();
    });

    on<SettingsCleanHiveEvent>((event, emit) async {
      emitPresentation(SettingsToastPresentationEvent(message: l10n.cleanStarting));
      await bridgeService.hiveCleanCommand(HiveCleanCommandIn(
        inProgressFiles: true,
      ));
      emitPresentation(SettingsToastPresentationEvent(message: l10n.cleanCompleted));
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
