class DeviceSettings {
  String rootFolder;
  int backupPeriod;
  List<FolderBinding> locations;

  DeviceSettings({required this.rootFolder, required this.backupPeriod, required this.locations});
}

class FolderBinding {
  int id;

  String dir;
  String type;
  String? value;

  FolderBinding({required this.id, required this.dir, required this.type, this.value});
}
