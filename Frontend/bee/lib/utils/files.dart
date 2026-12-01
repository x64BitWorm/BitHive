import 'dart:io';
import 'package:bit_hive/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import 'package:path_provider/path_provider.dart';

Future<void> copyAssetToLocal(String assetPath) async {
  final directory = await getApplicationDocumentsDirectory();

  final fileName = p.basename(assetPath);
  final localFile = File('${directory.path}/$fileName');

  if (!await localFile.exists()) {
    var data = await rootBundle.load(assetPath);

    List<int> bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    await localFile.writeAsBytes(bytes, flush: true);
  }
}

String bytesToHumanReadableSize(int bytes) {
  final units = [l10n.sizeUnitBytes, l10n.sizeUnitKilobytes, l10n.sizeUnitMegabytes, l10n.sizeUnitGigabytes, l10n.sizeUnitTerabytes];
  if (bytes == 0) return l10n.sizeZero;

  var size = bytes.toDouble();
  int unitIndex = 0;

  while (size >= 1024 && unitIndex < units.length - 1) {
    size /= 1024;
    unitIndex++;
  }

  if (unitIndex == 0) {
    return l10n.sizeBytesValue(bytes);
  }

  return l10n.sizeValue(size.toStringAsFixed(1), units[unitIndex]);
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
