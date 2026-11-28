import 'dart:convert';

class GetHiveStatusOut {
  final bool active;
  final bool isWritable;

  GetHiveStatusOut({required this.active, required this.isWritable});

  factory GetHiveStatusOut.fromJson(Map<String, dynamic> json) {
    return GetHiveStatusOut(
      active: json['active'] as bool,
      isWritable: json['isWritable'] as bool,
    );
  }
}

class HiveStartIn {
  final String workingPath;
  final String contentPath;
  final String backupContentPath;
  final String instantPath;
  final bool uploadBlocked;
  final String listenInterface;
  final int listenPort;

  HiveStartIn({
    required this.workingPath,
    required this.contentPath,
    required this.backupContentPath,
    required this.instantPath,
    required this.uploadBlocked,
    required this.listenInterface,
    required this.listenPort,
  });

  Map<String, dynamic> toJson() => {
    'workingPath': workingPath,
    'contentPath': contentPath,
    'backupContentPath': backupContentPath,
    'instantPath': instantPath,
    'uploadBlocked': uploadBlocked,
    'listenInterface': listenInterface,
    'listenPort': listenPort,
  };
}


class HiveListDevicesOut {
  final List<HiveDevice> devices;

  HiveListDevicesOut({required this.devices});

  factory HiveListDevicesOut.fromJson(Map<String, dynamic> json) {
    return HiveListDevicesOut(
      devices: (json['devices'] as List<dynamic>)
          .map((deviceJson) => HiveDevice.fromJson(deviceJson as Map<String, dynamic>))
          .toList(),
    );
  }
}

class HiveUpdateDeviceSettingsIn {
  final int id;
  final BackupSettings settings;
  final String name;
  final int permissions;

  HiveUpdateDeviceSettingsIn({required this.id, required this.settings, required this.name, required this.permissions});

  Map<String, dynamic> toJson() => {
    'deviceId': id,
    'settings': settings.toJson(),
    'name': name,
    'permissions': permissions,
  };
}

class HiveDevice {
  final int id;
  final String name;
  final DateTime? lastUploadedAt;
  final DateTime createdAt;
  final String? backupSettings;
  final int permissions;

  HiveDevice({
    required this.id,
    required this.name,
    this.lastUploadedAt,
    required this.createdAt,
    this.backupSettings,
    required this.permissions,
  });

  factory HiveDevice.fromJson(Map<String, dynamic> json) {
    return HiveDevice(
      id: json['ID'] as int,
      name: json['Name'] as String,
      lastUploadedAt: json['LastUploadedAt'] == null ? null : DateTime.parse(json['LastUploadedAt'] as String),
      createdAt: DateTime.parse(json['CreatedAt'] as String),
      backupSettings: json['BackupSettings'] as String?,
      permissions: json['Permissions'] as int,
    );
  }

  BackupSettings? get parsedBackupSettings {
    if (backupSettings == null || backupSettings!.isEmpty) return null;
    try {
      final map = jsonDecode(backupSettings!) as Map<String, dynamic>;
      return BackupSettings.fromJson(map);
    } catch (_) {
      return null;
    }
  }
}

class BackupPath {
  final String dir;
  final String type;
  final String value;

  BackupPath({
    required this.dir,
    required this.type,
    required this.value,
  });

  Map<String, dynamic> toJson() => {
    'dir': dir,
    'type': type,
    'value': value,
  };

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

class HiveSignoutDeviceIn {
  final int id;

  HiveSignoutDeviceIn({required this.id});

  Map<String, dynamic> toJson() => {
    'deviceId': id,
  };
}

class HiveCleanCommandIn {
  final bool inProgressFiles;

  HiveCleanCommandIn({required this.inProgressFiles});

  Map<String, dynamic> toJson() => {
    'inProgressFiles': inProgressFiles,
  };
}

class NewDeviceStartListenerOut {
  final String token;
  final String beeIP;

  NewDeviceStartListenerOut({required this.token, required this.beeIP});

  factory NewDeviceStartListenerOut.fromJson(Map<String, dynamic> json) {
    return NewDeviceStartListenerOut(
      token: json['token'] as String,
      beeIP: json['beeIP'] as String,
    );
  }
}
