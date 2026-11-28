import 'dart:convert';
import 'dart:math';

import 'package:bit_hive/models/settings_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../models/bridge_models.dart';
import '../models/last_sync_model.dart';

class SettingsService {
  late final SharedPreferences _prefs;

  static Future<SettingsService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsService._(prefs);
  }

  SettingsService._(this._prefs);

  Future<SettingsModel> getSettings() async {
    final hiveSetUp = _prefs.getBool('hiveSetUp');
    final encryptWithKey = _prefs.getString('encryptWithKey');

    return SettingsModel(hiveSetUp: hiveSetUp, encryptWithKey: encryptWithKey);
  }

  Future<void> setSettings(SettingsModel model) async {
    if (model.hiveSetUp != null) {
      await _prefs.setBool('hiveSetUp', model.hiveSetUp!);
    }
    if (model.encryptWithKey != null) {
      await _prefs.setString('encryptWithKey', model.encryptWithKey!);
    }
  }

  Future<void> removeSettings({bool encryptWithKey = false}) async {
    if (encryptWithKey) {
      await _prefs.remove('encryptWithKey');
    }
  }

  Future<GetBackupProfileOut?> getLastBackupProfile() async {
    final jsonStr = _prefs.getString('lastBackupProfile');
    if (jsonStr == null) return null;
    return GetBackupProfileOut.fromJson(
      jsonDecode(jsonStr) as Map<String, dynamic>,
    );
  }

  Future<void> updateLastBackupProfile(GetBackupProfileOut model) async {
    await _prefs.setString('lastBackupProfile', jsonEncode(model.toJson()));
  }

  Future<WorkerSetting?> getWorkerSetting() async {
    final jsonStr = _prefs.getString('lastWorkerSetting');
    if (jsonStr == null) return null;
    return WorkerSetting.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
  }

  Future<void> setWorkerSetting(WorkerSetting setting) async {
    await _prefs.setString('lastWorkerSetting', jsonEncode(setting.toJson()));
  }

  Future<LastSyncModel> getSyncStatus() async {
    final jsonStr = _prefs.getString('lastSyncStatus');
    if (jsonStr == null) {
      return LastSyncModel(
        totalBackupFiles: 0,
        totalBackupBytes: 0,
        lastSyncDate: DateTime.parse("2000-01-01"),
      );
    }
    return LastSyncModel.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
  }

  Future<void> updateSyncStatus(
    int addedBackupFiles,
    int addedBackupBytes,
  ) async {
    final existing = await getSyncStatus();
    final totalFiles = (existing?.totalBackupFiles ?? 0) + addedBackupFiles;
    final totalBytes = (existing?.totalBackupBytes ?? 0) + addedBackupBytes;

    final updated = LastSyncModel(
      totalBackupFiles: totalFiles,
      totalBackupBytes: totalBytes,
      lastSyncDate: DateTime.now(),
    );

    await _prefs.setString('lastSyncStatus', jsonEncode(updated.toJson()));
  }

  Future<void> leaveHive() async {
    await Workmanager().cancelAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    final tempDir = await getTemporaryDirectory();
    if (tempDir.existsSync()) {
      await for (final entity in tempDir.list()) {
        await entity.delete(recursive: true);
      }
    }

    final appDocDir = await getApplicationDocumentsDirectory();
    if (appDocDir.existsSync()) {
      await for (final entity in appDocDir.list()) {
        await entity.delete(recursive: true);
      }
    }

    final appSupDir = await getApplicationSupportDirectory();
    if (appSupDir.existsSync()) {
      await for (final entity in appSupDir.list()) {
        await entity.delete(recursive: true);
      }
    }
  }
}
