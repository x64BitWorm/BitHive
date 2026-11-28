import 'dart:convert';
import 'dart:typed_data';

class GeneralStatusOut {
  final bool active;

  GeneralStatusOut({required this.active});

  factory GeneralStatusOut.fromJson(Map<String, dynamic> json) {
    return GeneralStatusOut(active: json['active'] as bool);
  }
}

class BeeStartIn {
  final String workingPath;
  final String downloadsPath;
  final String? encryptWithKey;
  final int listenPort;

  BeeStartIn({required this.workingPath, required this.downloadsPath, this.encryptWithKey, required this.listenPort});

  Map<String, dynamic> toJson() => {
    'workingPath': workingPath,
    'downloadsPath': downloadsPath,
    'encryptWithKey': encryptWithKey,
    'listenPort': listenPort,
  };
}

class HiveUpdateDeviceSettingsIn {
  final int id;
  final BackupSettings settings;

  HiveUpdateDeviceSettingsIn({required this.id, required this.settings});

  Map<String, dynamic> toJson() => {
    'deviceId': id,
    'settings': settings.toJson(),
  };
}

class BackupPath {
  final String dir;
  final String type;
  final String value;

  BackupPath({required this.dir, required this.type, required this.value});

  Map<String, dynamic> toJson() => {'dir': dir, 'type': type, 'value': value};

  factory BackupPath.fromJson(Map<String, dynamic> json) {
    return BackupPath(
      dir: json['Dir'] as String,
      type: json['Type'] as String,
      value: json['Value'] as String,
    );
  }
}

class BackupSettings {
  final String rootFolder;
  final int backupPeriod;
  final List<BackupPath> backupPaths;

  BackupSettings({
    required this.rootFolder,
    required this.backupPeriod,
    required this.backupPaths,
  });

  Map<String, dynamic> toJson() => {
    'rootFolder': rootFolder,
    'backupPeriod': backupPeriod,
    'backupPaths': backupPaths.map((p) => p.toJson()).toList(),
  };

  factory BackupSettings.fromJson(Map<String, dynamic> json) {
    return BackupSettings(
      rootFolder: json['RootFolder'] as String,
      backupPeriod: json['BackupPeriod'] as int,
      backupPaths: (json['BackupPaths'] as List<dynamic>)
          .map((e) => BackupPath.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ErrorOut {
  final String? error;

  ErrorOut({this.error});

  Map<String, dynamic> toJson() => {'error': error};

  factory ErrorOut.fromJson(Map<String, dynamic> json) {
    return ErrorOut(error: json['error'] as String?);
  }
}

class BackupSettingsRuleOut {
  final String dir;
  final String type;
  final String value;

  BackupSettingsRuleOut({
    required this.dir,
    required this.type,
    required this.value,
  });

  Map<String, dynamic> toJson() => {'dir': dir, 'type': type, 'value': value};

  factory BackupSettingsRuleOut.fromJson(Map<String, dynamic> json) {
    return BackupSettingsRuleOut(
      dir: json['dir'] as String,
      type: json['type'] as String,
      value: json['value'] as String,
    );
  }
}

class GetBackupProfileOut {
  final String rootFolder;
  final int backupPeriod;
  final List<BackupSettingsRuleOut> backupPaths;
  final bool uploadBlocked;
  final ErrorOut? error;

  GetBackupProfileOut({
    required this.rootFolder,
    required this.backupPeriod,
    required this.backupPaths,
    required this.uploadBlocked,
    this.error,
  });

  Map<String, dynamic> toJson() => {
    'rootFolder': rootFolder,
    'backupPeriod': backupPeriod,
    'backupPaths': backupPaths.map((p) => p.toJson()).toList(),
    'uploadBlocked': uploadBlocked,
    'error': error?.toJson(),
  };

  factory GetBackupProfileOut.fromJson(Map<String, dynamic> json) {
    return GetBackupProfileOut(
      rootFolder: json['rootFolder'] as String? ?? '',
      backupPeriod: json['backupPeriod'] as int? ?? 0,
      backupPaths: ((json['backupPaths'] as List<dynamic>?) ?? [])
          .map((e) => BackupSettingsRuleOut.fromJson(e as Map<String, dynamic>))
          .toList(),
      uploadBlocked: json['uploadBlocked'] as bool? ?? false,
      error: json['error'] != null
          ? ErrorOut.fromJson(json['error'] as Map<String, dynamic>)
          : null,
    );
  }
}

class SyncTreeIn {
  final int deadlineSeconds;
  final List<String>? instantFiles;
  final List<String>? downloadFiles;
  final bool uploadDiff;
  final int? downloadNewerThanDays;

  SyncTreeIn({required this.deadlineSeconds, this.instantFiles, this.downloadFiles, this.uploadDiff = false, this.downloadNewerThanDays});

  Map<String, dynamic> toJson() => {
    'deadlineSeconds': deadlineSeconds,
    'instantFiles': instantFiles,
    'downloadFiles': downloadFiles,
    'uploadDiff': uploadDiff,
    'downloadNewerThanDays': downloadNewerThanDays,
  };
}

class SyncProcessingStateOut {
  final SyncStatusMessage? progress;
  final SyncTreeOut? result;

  SyncProcessingStateOut({
    required this.progress,
    required this.result,
  });

  factory SyncProcessingStateOut.fromJson(Map<String, dynamic> json) {
    return SyncProcessingStateOut(
      progress: json['progress'] != null
          ? SyncStatusMessage.fromJson(json['progress'] as Map<String, dynamic>)
          : null,
      result: json['result'] != null
          ? SyncTreeOut.fromJson(json['result'] as Map<String, dynamic>)
          : null,
    );
  }
}

class SyncStatusMessage {
  final int files;
  final int filesTotal;
  final int size;

  SyncStatusMessage({
    required this.files,
    required this.filesTotal,
    required this.size,
  });

  factory SyncStatusMessage.fromJson(Map<String, dynamic> json) {
    return SyncStatusMessage(
      files: json['files'] as int,
      filesTotal: json['filesTotal'] as int,
      size: json['size'] as int,
    );
  }
}

class SyncTreeFileOut {
  final int size;
  final String type;
  final String value;

  SyncTreeFileOut({
    required this.size,
    required this.type,
    required this.value,
  });

  factory SyncTreeFileOut.fromJson(Map<String, dynamic> json) {
    return SyncTreeFileOut(
      size: json['size'] as int,
      type: json['type'] as String,
      value: json['value'] as String,
    );
  }
}

class SyncTreeOut {
  final List<SyncTreeFileOut>? files;
  final int? filesLeft;
  final ErrorOut? error;

  SyncTreeOut({
    this.files,
    this.filesLeft,
    this.error,
  });

  int getTotalSize() {
    if (files == null) {
      return 0;
    }

    int result = 0;
    for (var file in files!) {
      result += file.size;
    }
    return result;
  }

  factory SyncTreeOut.fromJson(Map<String, dynamic> json) {
    return SyncTreeOut(
      files: json['files'] != null
          ? (json['files'] as List<dynamic>)
                .map((e) => SyncTreeFileOut.fromJson(e as Map<String, dynamic>))
                .toList()
          : null,
      filesLeft: json['filesLeft'] != null
          ? json['filesLeft'] as int
          : null,
      error: json['error'] != null
          ? ErrorOut.fromJson(json['error'] as Map<String, dynamic>)
          : null,
    );
  }
}

class IsHostDetectedIn {
  final String? address;

  IsHostDetectedIn({this.address});

  Map<String, dynamic> toJson() => {'address': address};
}

class ListTreeIn {
  final String? path;

  ListTreeIn({this.path});

  Map<String, dynamic> toJson() => {'path': path};
}

class ListTreeEntry {
  final String name;
  final int size;
  final bool isDir;
  final DateTime createdAt;

  ListTreeEntry({required this.name, required this.size, required this.isDir, required this.createdAt});

  factory ListTreeEntry.fromJson(Map<String, dynamic> json) {
    return ListTreeEntry(
      name: json['name'] as String,
      size: json['size'] as int,
      isDir: json['isDir'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class ListTreeOut {
  final String path;
  final String? beePath;
  final String? error;
  final List<ListTreeEntry> entries;

  ListTreeOut({required this.path, this.beePath, this.error, required this.entries});

  factory ListTreeOut.fromJson(Map<String, dynamic> json) {
    return ListTreeOut(
      path: json['path'] as String,
      beePath: json['beePath'] as String?,
      error: json['error'] as String?,
      entries: (json['entries'] as List<dynamic>?)
          ?.map((e) => ListTreeEntry.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}

class KeysCommandIn {
  final String command;
  final KeyPair? key;

  KeysCommandIn({required this.command, this.key});

  Map<String, dynamic> toJson() => {
    'command': command,
    'key': key?.toJson(),
  };
}

class KeyPair {
  final String? id;
  final String? value;
  final DateTime? createdAt;

  KeyPair({this.id, this.value, this.createdAt});

  factory KeyPair.fromJson(Map<String, dynamic> json) {
    return KeyPair(
      id: json['id'] as String,
      value: json['value'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'value': value,
  };
}

class KeysCommandOut {
  final List<KeyPair> keys;
  final ErrorOut? error;

  KeysCommandOut({required this.keys, this.error});

  factory KeysCommandOut.fromJson(Map<String, dynamic> json) {
    return KeysCommandOut(
      keys: (json['keys'] as List<dynamic>?)
          ?.map((e) => KeyPair.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      error: json['error'] != null
          ? ErrorOut.fromJson(json['error'] as Map<String, dynamic>)
          : null,
    );
  }
}

class GetThumbnailsIn {
  final String path;
  final List<String> files;

  GetThumbnailsIn({required this.path, required this.files});

  Map<String, dynamic> toJson() => {
    'path': path,
    'files': files,
  };
}

class GetThumbnailsOut {
  final Map<String, Uint8List> thumbnails;

  GetThumbnailsOut({required this.thumbnails});

  factory GetThumbnailsOut.fromJson(Map<String, dynamic> json) {
    final raw = json['thumbnails'] as Map<String, dynamic>?;
    return GetThumbnailsOut(
      thumbnails: (raw ?? const {})
          .map((k, v) => MapEntry(k, base64Decode(v as String))),
    );
  }
}
