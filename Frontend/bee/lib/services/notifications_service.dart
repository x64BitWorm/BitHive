import 'package:bit_hive/services/settings_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';

import '../main.dart';
import '../models/settings_model.dart';
import 'log_service.dart';

class NotificationsService {
  static const taskNotificationsId = 'BeeNotifications';

  final SettingsService _settingsService = getIt<SettingsService>();
  final LogService _logService = getIt<LogService>();

  static final FlutterLocalNotificationsPlugin notifications =
    FlutterLocalNotificationsPlugin();

  static Future<NotificationsService> init() async {
    return NotificationsService._();
  }

  NotificationsService._();

  Future<void> showSyncReminder(DateTime lastSyncDate) async {
    _logService.log("[Notification] Sync remainder shown");
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid);
    await notifications.initialize(initializationSettings);

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
    AndroidNotificationDetails(
      'bithive_channel_id',
      'Sync Reminders',
      channelDescription: 'Sync reminder messages',
    );
    const NotificationDetails platformChannelSpecifics =
    NotificationDetails(android: androidPlatformChannelSpecifics);

    await notifications.show(
      0,
      'What about sync?',
      'No synchronization for ${DateTime.now().difference(lastSyncDate).inDays} days',
      platformChannelSpecifics,
    );
  }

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

    await rescheduleNotificationsWorker();
    _logService.log("[Worker] IsNotificationsEnabled set to $isEnabled");
  }

  Future<void> processNotifications() async {
    final lastSetting = await _settingsService.getWorkerSetting();
    final syncStatus = await _settingsService.getSyncStatus();
    if (lastSetting == null) {
      return;
    }

    await rescheduleNotificationsWorker();

    var nextSyncDeadline = syncStatus.lastSyncDate.add(Duration(days: lastSetting.syncPeriodDays));
    if (lastSetting.isNotificationsEnabled && nextSyncDeadline.isBefore(DateTime.now())) {
      await showSyncReminder(syncStatus.lastSyncDate);
    }
  }

  Future<void> rescheduleNotificationsWorker() async {
    await Workmanager().cancelByUniqueName(taskNotificationsId);
    final lastSetting = await _settingsService.getWorkerSetting();
    final syncStatus = await _settingsService.getSyncStatus();
    if (lastSetting == null || !lastSetting.isNotificationsEnabled) {
      return;
    }

    var nextSyncDeadline = syncStatus.lastSyncDate.add(Duration(days: lastSetting.syncPeriodDays));
    var delay = nextSyncDeadline.difference(DateTime.now());
    if (nextSyncDeadline.isBefore(DateTime.now())) {
      delay = Duration(days: 3);
    }

    await Workmanager().registerOneOffTask(
      taskNotificationsId,
      taskNotificationsId,
      initialDelay: delay,
    );
  }
}
