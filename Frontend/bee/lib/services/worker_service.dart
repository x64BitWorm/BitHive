import 'package:bit_hive/models/settings_model.dart';
import 'package:bit_hive/services/settings_service.dart';
import 'package:workmanager/workmanager.dart';

import '../main.dart';
import '../models/bridge_models.dart';
import '../utils/date.dart';
import 'bridge_service.dart';
import 'log_service.dart';

class WorkerService {
  static const taskInitialSyncId = 'BeeInitialSync';
  static const taskContinuationSyncId = 'BeeContinuationSync';

  final BridgeService _bridgeService = getIt<BridgeService>();
  final SettingsService _settingsService = getIt<SettingsService>();
  final LogService _logService = getIt<LogService>();

  static Future<WorkerService> init() async {
    return WorkerService._();
  }

  WorkerService._();

  Future<void> processInitialSync() async {
    _logService.log("[Worker] Initial sync started");
    await Workmanager().cancelByUniqueName(taskContinuationSyncId);
    await Workmanager().registerPeriodicTask(
      taskContinuationSyncId,
      taskContinuationSyncId,
      frequency: Duration(minutes: 20),
      constraints: Constraints(
        networkType: NetworkType.unmetered,
        requiresBatteryNotLow: true,
      ),
    );
    await processContinuationSync();
  }

  Future<void> processContinuationSync() async {
    _logService.log("[Worker] Continuation sync started");

    final lastSetting = await _settingsService.getWorkerSetting();
    if (lastSetting != null && DateTime.now().difference(lastSetting.syncLastDate).inMinutes < 10) {
      _logService.log("[Worker] Skip, too early");
      return;
    }
    if (lastSetting == null) {
      _logService.log("[Worker] Skip, not initialized");
      return;
    }
    await _settingsService.setWorkerSetting(
        WorkerSetting(
            syncPeriodDays: lastSetting.syncPeriodDays,
            syncLastDate: DateTime.now(),
        )
    );

    var isHostDetected = (await _bridgeService.beeIsHostDetected()).active;
    if (!isHostDetected) {
      _logService.log("[Worker] Skip, host not detected");
      return;
    }

    final profile = await _bridgeService.beeFlowGetBackupProfile();
    if (profile.error?.error != null) {
      _logService.log("[Worker] Skip, profile error '${profile.error?.error}'");
    } else {
      await setSyncPeriod(profile.backupPeriod ~/ dayInNanos);
    }

    var result = await _bridgeService.beeFlowSyncTree(SyncTreeIn(deadlineSeconds: 9 * 60));
    if (result.error?.error != null) {
      _logService.log("[Worker] Fail, '${result.error?.error}'");
      return;
    }

    _logService.log("[Worker] Processed ${result.files?.length} files, ${result.getTotalSize() / (1024 * 1024)} mb");
    if (result.filesLeft == 0) {
      await Workmanager().cancelByUniqueName(taskContinuationSyncId);
      _logService.log("[Worker] Iteration finished");
    }
  }

  Future<void> setSyncPeriod(int days) async {
    if (days <= 0 || days > 30) {
      return;
    }
    final lastSetting = await _settingsService.getWorkerSetting();
    if (lastSetting?.syncPeriodDays == days) {
      return;
    }
    await Workmanager().cancelByUniqueName(taskInitialSyncId);
    await Workmanager().registerPeriodicTask(
      taskInitialSyncId,
      taskInitialSyncId,
      frequency: Duration(hours: days), // TODO days: days
      constraints: Constraints(
        networkType: NetworkType.unmetered,
        requiresBatteryNotLow: true,
      ),
    );
    await _settingsService.setWorkerSetting(
      WorkerSetting(syncPeriodDays: days, syncLastDate: lastSetting?.syncLastDate ?? DateTime(2000)),
    );
    _logService.log("[Worker] Period set to $days days");
  }
}
