import 'package:bit_hive/models/settings_model.dart';
import 'package:bit_hive/utils/files.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:disks_desktop/disks_desktop.dart';
import 'package:disk_space_2/disk_space_2.dart';
import 'package:path/path.dart' as p;

class SettingsService {
  late final SharedPreferences _prefs;

  static Future<SettingsService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsService._(prefs);
  }

  SettingsService._(this._prefs);

  Future<SettingsModel> getSettings() async {
    final contentPath = _prefs.getString('contentPath');
    final maxSizeGb = _prefs.getInt('maxSizeGb');
    final backupContentPath = _prefs.getString('backupContentPath') ?? '';

    return SettingsModel(
      contentPath: contentPath,
      backupContentPath: backupContentPath,
      maxSizeGb: maxSizeGb,
    );
  }

  Future<void> setSettings(SettingsModel model) async {
    if (model.contentPath != null) {
      await _prefs.setString('contentPath', model.contentPath!);
    }

    if (model.backupContentPath != null) {
      await _prefs.setString('backupContentPath', model.backupContentPath!);
    }

    if (model.maxSizeGb != null) {
      await _prefs.setInt('maxSizeGb', model.maxSizeGb!);
    } else {
      await _prefs.remove("maxSizeGb");
    }
  }

  Future<String> getDefaultHiveFolder() async {
    final repository = DisksRepository();
    final disks = await repository.query;

    if (disks.isEmpty) {
      return "";
    }

    var maxSize = 0.0;
    var maxMountPoint = "";

    for (var disk in disks) {
      for (var point in disk.mountpoints) {
        var freeSpace = await DiskSpace.getFreeDiskSpaceForPath(point.path);
        if (freeSpace! > maxSize) {
          maxSize = freeSpace;
          maxMountPoint = point.path;
        }
      }
    }

    return p.join(maxMountPoint, "BitHive");
  }

  Future<void> resetHive() async {
    final appDocumentsDir = (await getApplicationSupportDirectory()).path;
    if (appDocumentsDir.isEmpty) {
      return;
    }

    await clearFolder(appDocumentsDir);
  }
}
