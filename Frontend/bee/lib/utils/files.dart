import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import 'package:path_provider/path_provider.dart';

Future<void> copyAssetToLocal(String assetPath) async {
  // 1. Get the local app directory path
  final directory = await getApplicationDocumentsDirectory();

  // 2. Define the target file path
  // This will be in: /data/user/0/com.package.name/app_flutter/ (on Android)
  final fileName = p.basename(assetPath);
  final localFile = File('${directory.path}/$fileName');

  // 3. Only copy if the file doesn't already exist (optional)
  if (!await localFile.exists()) {
    // 4. Load asset as ByteData
    var data = await rootBundle.load(assetPath);

    // 5. Convert to List<int> and write to local file
    List<int> bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    await localFile.writeAsBytes(bytes, flush: true);
  }
}

String bytesToHumanReadableSize(int bytes) {
  const units = ['b', 'Kb', 'Mb', 'Gb', 'Tb'];
  if (bytes == 0) return '0b';

  var size = bytes.toDouble();
  int unitIndex = 0;

  while (size >= 1024 && unitIndex < units.length - 1) {
    size /= 1024;
    unitIndex++;
  }

  if (unitIndex == 0) {
    return '${bytes}b';
  }

  return '${size.toStringAsFixed(1)}${units[unitIndex]}';
}

class SyncFilesCounterHelper {
  var lastFilesCount = 0;
  var lastFilesSize = 0;

  (int count, int size) getDiff(int filesCount, int filesSize) {
    var result = (filesCount - lastFilesCount, filesSize - lastFilesSize);
    lastFilesCount = filesCount;
    lastFilesSize = filesSize;
    return result;
  }
}

String extractName(String path) {
  return File(path).path.split(Platform.pathSeparator).last;
}

Future<List<String>> listExistingFiles(String? path) async {
  if (path == null) {
    return [];
  }

  final dir = Directory(path);
  if (!await dir.exists()) {
    return [];
  }

  final result = <String>[];
  await for (final entity in dir.list(recursive: false)) {
    if (entity is File) {
      result.add(entity.path);
    }
  }

  return result;
}

Future<bool> fileExists(String path) async {
  final file = File(path);

  if (await file.exists()) {
    return true;
  }
  return false;
}
