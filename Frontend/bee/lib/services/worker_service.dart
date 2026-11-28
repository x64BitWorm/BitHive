import 'dart:async';

import 'package:bit_hive/models/settings_model.dart';
import 'package:bit_hive/services/settings_service.dart';
import 'package:workmanager/workmanager.dart';

import '../main.dart';
import '../models/bridge_models.dart';
import '../utils/date.dart';
import '../utils/files.dart';
import 'bridge_service.dart';
import 'log_service.dart';
import 'notifications_service.dart';

class WorkerService {
  static const taskInitialSyncId = 'BeeInitialSync';
  static const taskContinuationSyncId = 'BeeContinuationSync';

  final BridgeService _bridgeService = getIt<BridgeService>();
  final NotificationsService _notificationsService = getIt<NotificationsService>();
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
      frequency: Duration(minutes: 30),
      flexInterval: Duration(minutes: 10),
      constraints: Constraints(
        networkType: NetworkType.unmetered,
        requiresBatteryNotLow: true,
      ),
    );

    final lastSetting = await _settingsService.getWorkerSetting();
    if (lastSetting != null) {
      await _settingsService.setWorkerSetting(
          WorkerSetting(
              syncPeriodDays: lastSetting.syncPeriodDays,
              syncLastDate: lastSetting.syncLastDate,
              attempt: 1,
              isEnabled: lastSetting.isEnabled,
              isNotificationsEnabled: lastSetting.isNotificationsEnabled,
          )
      );
    }

    await processContinuationSync();
  }

  Future<void> processContinuationSync() async {
    _logService.log("[Worker] Continuation sync started");

    final lastSetting = await _settingsService.getWorkerSetting();
    if (lastSetting == null) {
      _logService.log("[Worker] Skip, not initialized");
      return;
    }
    if (DateTime.now().difference(lastSetting.syncLastDate).inMinutes < 10) {
      _logService.log("[Worker] Skip, too early");
      return;
    }

    if (lastSetting.attempt > 40) {
      _logService.log("[Worker] Skip, too many attempts");
      await Workmanager().cancelByUniqueName(taskContinuationSyncId);
      return;
    }

    await _settingsService.setWorkerSetting(
        WorkerSetting(
            syncPeriodDays: lastSetting.syncPeriodDays,
            syncLastDate: DateTime.now(),
            attempt: lastSetting.attempt + 1,
            isEnabled: lastSetting.isEnabled,
            isNotificationsEnabled: lastSetting.isNotificationsEnabled,
        )
    );

    var isHostDetected = (await _bridgeService.beeIsHostDetected(IsHostDetectedIn())).active;
    if (!isHostDetected) {
      _logService.log("[Worker] Skip, host not detected");
      return;
    }

    final profile = await _bridgeService.beeFlowGetBackupProfile();
    if (profile.error?.error != null) {
      _logService.log("[Worker] Skip, profile error '${profile.error?.error}'");
      return;
    } else {
      await setSyncPeriod(profile.backupPeriod ~/ dayInNanos);
    }

    if (profile.uploadBlocked) {
      _logService.log("[Worker] Start fail - uploadBlocked");
      await Workmanager().cancelByUniqueName(taskContinuationSyncId);
      return;
    }

    var error = await _bridgeService.beeFlowSyncStart(SyncTreeIn(deadlineSeconds: 9 * 60, uploadDiff: true));
    if (error != null) {
      _logService.log("[Worker] Start fail, '$error'");
      return;
    }

    var counterHelper = SyncFilesCounterHelper();
    Future<void> timerCallback(Timer timer) async {
      final result = await _bridgeService.beeFlowSyncStatus();
      if (result.progress != null) {
        var (count, size) = counterHelper.getDiff(result.progress!.files, result.progress!.size);
        if (count > 0) {
          await _settingsService.updateSyncStatus(count, size);
        }
      }
    }
    var timer = Timer.periodic(const Duration(seconds: 5), timerCallback);

    _logService.log("[Worker] Waiting to finish...");
    error = await _bridgeService.beeFlowSyncWait();
    await timerCallback(timer);
    timer.cancel();
    if (error != null) {
      _logService.log("[Worker] Fail, '$error'");
    }

    var result = (await _bridgeService.beeFlowSyncStatus()).result;
    if (result == null) {
      _logService.log("[Worker] Result is null");
      return;
    }
    if (result.error?.error != null) {
      _logService.log("[Worker] Result error = ${result.error?.error}");
    }

    final isFinished = result.error?.error == null && (result.filesLeft ?? 0) == 0;
    if (isFinished) {
      await _settingsService.updateSyncStatus(0, 0);
    } else {
      _logService.log("[Worker] Not finished, ${result.filesLeft} files left");
    }

    _logService.log("[Worker] Processed ${result.files?.length} files, ${result.getTotalSize() / (1024 * 1024)} mb");
    if (isFinished) {
      _logService.log("[Worker] Iteration finished");
      await Workmanager().cancelByUniqueName(taskContinuationSyncId);
    }
  }

  Future<(bool success, bool allSynced)> processInstantSync(void Function(SyncProcessingStateOut) ?onMessage, {List<String>? instantFiles, int? downloadNewerThanDays}) async {
    if (instantFiles != null && downloadNewerThanDays != null) {
      _logService.log("[Instant] Skip, wrong invariant");
      return (false, false);
    }

    var operationName = "Sync";
    if (instantFiles != null) {
      operationName = "Share";
    } else if (downloadNewerThanDays != null) {
      operationName = "Sync back";
    }

    _logService.log("[Instant] $operationName started");

    var isHostDetected = (await _bridgeService.beeIsHostDetected(IsHostDetectedIn())).active;
    if (!isHostDetected) {
      _logService.log("[Instant] Skip, host not detected");
      return (false, false);
    }

    final profile = await _bridgeService.beeFlowGetBackupProfile();
    if (profile.error?.error != null) {
      _logService.log("[Instant] Skip, profile error '${profile.error?.error}'");
      return (false, false);
    }

    if (profile.uploadBlocked && downloadNewerThanDays == null) {
      _logService.log("[Instant] Start fail - uploadBlocked");
      return (false, false);
    }

    var error = await _bridgeService.beeFlowSyncStart(SyncTreeIn(
      deadlineSeconds: 8 * 60 * 60,
      instantFiles: instantFiles,
      uploadDiff: instantFiles == null && downloadNewerThanDays == null,
      downloadNewerThanDays: downloadNewerThanDays,
    ));
    if (error != null) {
      _logService.log("[Instant] Start fail, '$error'");
      return (false, false);
    }

    var counterHelper = SyncFilesCounterHelper();
    Future<void> timerCallback(Timer timer) async {
      final result = await _bridgeService.beeFlowSyncStatus();
      if (result.progress != null) {
        var (count, size) = counterHelper.getDiff(result.progress!.files, result.progress!.size);
        if (count > 0) {
          await _settingsService.updateSyncStatus(count, size);
        }
      }
      if (result.result == null) {
        onMessage?.call(result);
      }
    }
    var timer = Timer.periodic(const Duration(seconds: 3), timerCallback);

    error = await _bridgeService.beeFlowSyncWait();
    await timerCallback(timer);
    timer.cancel();
    if (error != null) {
      _logService.log("[Instant] Fail, '$error'");
      return (false, false);
    }

    var result = (await _bridgeService.beeFlowSyncStatus()).result;
    if (result == null) {
      _logService.log("[Instant] Result is null");
      return (false, false);
    }
    if (result.error?.error != null) {
      _logService.log("[Instant] Result error = ${result.error?.error}");
    }

    final isSuccess = result.error?.error == null && (result.filesLeft ?? 0) == 0;
    if (isSuccess) {
      await _settingsService.updateSyncStatus(0, 0);
    } else {
      _logService.log("[Instant] Not finished, ${result.filesLeft} files left");
    }

    _logService.log("[Instant] Processed ${result.files?.length} files, ${result.getTotalSize() / (1024 * 1024)} mb");
    return (isSuccess, isSuccess && (result.files?.length ?? 0) == 0);
  }

  Future<bool> cancelInstantSync() async {
    var result = await _bridgeService.beeFlowSyncCancel();
    _logService.log("[Instant] Canceling sync: ${result == null ? "success" : result.toString()}");
    return result == null;
  }

  Future<bool> getWorkerEnabled() async {
    final lastSetting = await _settingsService.getWorkerSetting();
    return lastSetting?.isEnabled ?? true;
  }

  Future<void> setWorkerEnabled(bool isEnabled) async {
    final lastSetting = await _settingsService.getWorkerSetting();
    if (lastSetting == null || lastSetting.isEnabled == isEnabled) {
      return;
    }

    await rescheduleBackgroundWorker(lastSetting.syncPeriodDays, isEnabled);

    await _settingsService.setWorkerSetting(
      WorkerSetting(
        syncPeriodDays: lastSetting.syncPeriodDays,
        syncLastDate: lastSetting.syncLastDate,
        attempt: lastSetting.attempt,
        isEnabled: isEnabled,
        isNotificationsEnabled: lastSetting.isNotificationsEnabled,
      ),
    );
    _logService.log("[Worker] IsEnabled set to $isEnabled");
  }

  Future<void> setSyncPeriod(int days) async {
    if (days < 1 || days > 30) {
      return;
    }
    final lastSetting = await _settingsService.getWorkerSetting();
    if (lastSetting?.syncPeriodDays == days) {
      return;
    }

    var isEnabled = lastSetting?.isEnabled ?? true;
    await rescheduleBackgroundWorker(days, isEnabled);

    await _settingsService.setWorkerSetting(
      WorkerSetting(
          syncPeriodDays: days,
          syncLastDate: lastSetting?.syncLastDate ?? DateTime(2000),
          attempt: 0,
          isEnabled: isEnabled,
          isNotificationsEnabled: lastSetting?.isNotificationsEnabled ?? false,
      ),
    );

    _logService.log("[Worker] Period set to $days days");
  }

  Future<void> rescheduleBackgroundWorker(int days, bool isEnabled) async {
    await Workmanager().cancelByUniqueName(taskInitialSyncId);
    await Workmanager().cancelByUniqueName(taskContinuationSyncId);
    if (isEnabled) {
      await Workmanager().registerPeriodicTask(
        taskInitialSyncId,
        taskInitialSyncId,
        frequency: Duration(days: days),
        constraints: Constraints(
          networkType: NetworkType.unmetered,
          requiresBatteryNotLow: true,
        ),
      );
    }
  }
}
