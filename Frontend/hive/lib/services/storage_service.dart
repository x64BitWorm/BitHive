import 'dart:io';

import 'package:bit_hive/services/settings_service.dart';
import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;

import '../main.dart';
import '../models/storage_models.dart';

class StorageService {
  final SettingsService settingsService = getIt<SettingsService>();

  static Future<StorageService> init() async {
    return StorageService._();
  }

  StorageService._();

  Future<StorageStatus?> getStatus() async {
    final settings = await settingsService.getSettings();
    final path = settings.contentPath;
    if (path == null || path.isEmpty) {
      return null;
    }

    final dir = Directory(path);
    if (!await dir.exists()) {
      return null;
    }

    var totalSize = 0;
    var filesCount = 0;

    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        filesCount++;
        try {
          totalSize += await entity.length();
        } catch (_) {
          // Skip files we can't read
        }
      }
    }

    final sizeGb = totalSize ~/ (1024 * 1024 * 1024);

    return StorageStatus(
      sizeGb: sizeGb,
      filesCount: filesCount,
    );
  }

  Future<bool> openContentFolderInExplorer() async {
    final settings = await settingsService.getSettings();
    final path = settings.contentPath;
    if (path == null || path.isEmpty) {
      return false;
    }

    if (Platform.isWindows) {
      await Process.run(
        'explorer.exe',
        [path],
      );
      return true;
    }

    return false;
  }

  Future<String?> selectContentRootFolder() async {
    final settings = await settingsService.getSettings();
    final path = settings.contentPath;
    if (path == null || path.isEmpty) {
      return null;
    }

    final selectedDirectory = await getDirectoryPath(
      initialDirectory: path,
      canCreateDirectories: true,
      confirmButtonText: 'Select',
    );
    if (selectedDirectory == null || !p.equals(p.dirname(selectedDirectory), path)) {
      return null;
    }

    final lastFolder = Directory(selectedDirectory).uri.pathSegments
        .lastWhere((segment) => segment.isNotEmpty);
    return lastFolder;
  }

  Future<String?> selectFolder() async {
    final settings = await settingsService.getSettings();
    final path = settings.contentPath;
    if (path == null || path.isEmpty) {
      return null;
    }

    final selectedDirectory = await getDirectoryPath(
      initialDirectory: path,
      canCreateDirectories: true,
      confirmButtonText: 'Select',
    );

    return selectedDirectory;
  }
}
