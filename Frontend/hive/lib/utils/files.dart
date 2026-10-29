import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String> getDesktopDownloads() async {
  if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
    final Directory? downloadsDir = await getDownloadsDirectory();
    if (downloadsDir != null) {
      return downloadsDir.path;
    }
  }

  throw Exception("Unsupported platform");
}

Future<void> clearFolder(String dirPath) async {
  final dir = Directory(dirPath);

  if (await dir.exists()) {
    await for (final entity in dir.list(recursive: false)) {
      await entity.delete(recursive: true);
    }
  }
}

bool isFolderInside(String parentDir, String childDir) {
  return p.isWithin(p.normalize(Directory(parentDir).path), p.normalize(Directory(childDir).path));
}
