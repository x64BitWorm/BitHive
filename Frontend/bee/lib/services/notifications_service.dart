import 'dart:math';

import 'package:bit_hive/services/settings_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';

import '../l10n/l10n.dart';
import '../main.dart';
import '../models/settings_model.dart';
import 'log_service.dart';

class NotificationsService {
  static const taskNotificationsId = 'BeeNotifications';

  final SettingsService _settingsService = getIt<SettingsService>();
  final LogService _logService = getIt<LogService>();

  FlutterLocalNotificationsPlugin? notifications;

  static Future<NotificationsService> init() async {
    return NotificationsService._();
  }

  NotificationsService._();

  Future<bool> getNotificationsEnabled() async {
    final lastSetting = await _settingsService.getWorkerSetting();
    return lastSetting?.isNotificationsEnabled ?? false;
  }

  Future<void> setNotificationsEnabled(bool isEnabled) async {
    final lastSetting = await _settingsService.getWorkerSetting();
    if (lastSetting == null || lastSetting.isNotificationsEnabled == isEnabled) {
      return;
    }

    await _settingsService.setWorkerSetting(
      WorkerSetting(
        syncPeriodDays: lastSetting.syncPeriodDays,
        syncLastDate: lastSetting.syncLastDate,
        attempt: lastSetting.attempt,
        isEnabled: lastSetting.isEnabled,
        isNotificationsEnabled: isEnabled,
      ),
    );

    await _setupWorker();
    _logService.log("[Worker] IsNotificationsEnabled set to $isEnabled");
  }

  Future<void> processNotifications() async {
    final lastSetting = await _settingsService.getWorkerSetting();
    final syncStatus = await _settingsService.getSyncStatus();
    if (lastSetting == null) {
      return;
    }

    var nextSyncDeadline = syncStatus.lastSyncDate.add(Duration(days: lastSetting.syncPeriodDays));
    if (lastSetting.isNotificationsEnabled && nextSyncDeadline.isBefore(DateTime.now())) {
      await _showSyncReminder(syncStatus.lastSyncDate);
    }
  }

  Future<void> _setupWorker() async {
    await Workmanager().cancelByUniqueName(taskNotificationsId);

    final lastSetting = await _settingsService.getWorkerSetting();
    if (lastSetting == null || !lastSetting.isNotificationsEnabled) {
      return;
    }

    await Workmanager().registerPeriodicTask(
      taskNotificationsId,
      taskNotificationsId,
      frequency: Duration(days: 1),
      flexInterval: Duration(hours: 12),
    );
  }

  Future<void> _showSyncReminder(DateTime lastSyncDate) async {
    _logService.log("[Notification] Sync remainder shown");
    notifications ??= FlutterLocalNotificationsPlugin();
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid);
    await notifications!.initialize(initializationSettings);

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
    AndroidNotificationDetails(
      'bithive_channel_id',
      'Sync Reminders',
      channelDescription: 'Sync reminder messages',
    );
    const NotificationDetails platformChannelSpecifics =
    NotificationDetails(android: androidPlatformChannelSpecifics);

    final neverSynced = lastSyncDate.year < 2001;
    // Runs in the WorkManager background isolate, where the platform locale may be
    // unavailable: use the language saved by the main isolate at app start.
    final appL10n = await loadSavedL10n();

    await notifications!.show(
      Random().nextInt(2000000000),
      appL10n.syncReminderTitle,
      neverSynced
          ? appL10n.syncReminderNeverSynced
          : appL10n.syncReminderDaysAgo(DateTime.now().difference(lastSyncDate).inDays),
      platformChannelSpecifics,
    );
  }
}
