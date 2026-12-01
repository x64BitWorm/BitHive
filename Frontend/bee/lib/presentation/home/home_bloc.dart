import 'dart:async';

import 'package:bit_hive/models/bridge_models.dart';
import 'package:bit_hive/services/worker_service.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_handler/share_handler.dart';

import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../models/dashboard_item.dart';
import '../../models/progress_block.dart';
import '../../services/bridge_service.dart';
import '../../services/log_service.dart';
import '../../services/settings_service.dart';
import '../../utils/date.dart';
import '../../utils/files.dart';
import 'home_event.dart';
import 'home_presentation_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState>
    with BlocPresentationMixin<HomeState, HomePresentationEvent>{
  final BridgeService bridgeService = getIt<BridgeService>();
  final WorkerService workerService = getIt<WorkerService>();
  final SettingsService settingsService = getIt<SettingsService>();
  final LogService logService = getIt<LogService>();
  final shareHandler = ShareHandler.instance;

  HomeBloc() : super(HomeInitState()) {
    on<HomeInitEvent>((event, emit) async {
      var isHostDetected = false;
      try {
        isHostDetected = (await bridgeService.beeIsHostDetected(IsHostDetectedIn())).active;
        if (isHostDetected) {
          final profile = await bridgeService.beeFlowGetBackupProfile();
          if (profile.error?.error == null) {
            await workerService.setSyncPeriod(profile.backupPeriod ~/ dayInNanos);
          }

          SharedMedia? initialMedia = await shareHandler.getInitialSharedMedia();
          if (initialMedia?.attachments != null) {
            emitPresentation(FilesSharedEvent(files: initialMedia!.attachments!.map((item) => item!.path).toList()));
            return;
          }
        }
      } catch (e) {
        logService.log("[Home] Init failed '$e'");
        emitPresentation(HomeToastPresentationEvent(message: l10n.homeCannotLoadBackupProfile));
      }

      final backupProfile = await settingsService.getLastBackupProfile();
      final syncStatus = await settingsService.getSyncStatus();

      var locations = "-";
      var everyStr = "-";
      if (backupProfile != null) {
        locations = backupProfile.backupPaths.map((x) => x.dir).join(", ");
        everyStr = intDurationToHumanReadable(backupProfile.backupPeriod);
      } else {
        emitPresentation(HomeToastPresentationEvent(message: l10n.homeBackupProfileIsEmpty));
      }

      emit(
        HomeSetItemsState(
          items: [
            DashboardItem(
              title: l10n.homeSyncTitle,
              info: l10n.homeSyncEvery(everyStr, formatDate(syncStatus.lastSyncDate)),
              icon: Icons.wifi,
              color: isHostDetected ? Colors.cyan : Colors.grey.shade600,
              button: isHostDetected ? DashboardItemButton(
                  text: l10n.homeSyncNow,
                  color: Colors.cyan.shade800,
                  onPressed: () => add(SyncNowEvent()),
              ) : null,
            ),
            DashboardItem(
              title: l10n.homeStorageTitle,
              info: l10n.homeStorageInfo(syncStatus.totalBackupFiles, bytesToHumanReadableSize(syncStatus.totalBackupBytes)),
              icon: Icons.backup,
              color: Colors.cyan,
              button: DashboardItemButton(
                text: l10n.homeStorageSettings,
                color: Colors.cyan.shade800,
                onPressed: () => emitPresentation(SyncSettingsEvent()),
              ),
            ),
            DashboardItem(
              title: l10n.homeLocationsTitle,
              info: locations,
              icon: Icons.folder,
              color: Colors.cyan,
            ),
          ],
          isHostDetected: isHostDetected,
        ),
      );
    });

    on<SyncNowEvent>((event, emit) async {
      void processProgressChange(SyncProcessingStateOut message) async {
        if (message.progress != null) {
          emit((state as HomeSetItemsState).copyWith(progressBlock: ProgressBlock(
            title: l10n.homeSyncInProgress(message.progress!.files, message.progress!.filesTotal, bytesToHumanReadableSize(message.progress!.size)),
            value: message.progress!.files,
            maxValue: message.progress!.filesTotal,
          )));
        }
      }

      emit((state as HomeSetItemsState).copyWith(
        progressBlock: ProgressBlock(title: l10n.homeSyncStarting, value: 0, maxValue: 1),
      ));
      var (success, allSynced) = await workerService.processInstantSync(processProgressChange);
      if (!success) {
        emit((state as HomeSetItemsState).copyWith(
          progressBlock: ProgressBlock(
              title: l10n.homeSyncFailed, value: 0, maxValue: 1, status: .fail),
        ));
        return;
      }
      emit((state as HomeSetItemsState).copyWith(
        progressBlock: ProgressBlock(
            title: allSynced ? l10n.homeAlreadySynced : l10n.homeSyncCompleted, value: 0, maxValue: 1, status: .done),
      ));
    });

    on<SyncStopEvent>((event, emit) async {
      emit((state as HomeSetItemsState).zeroWith(progressBlock: true));
      await workerService.cancelInstantSync();
    });
  }
}
