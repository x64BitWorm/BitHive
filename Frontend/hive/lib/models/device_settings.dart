import 'package:uuid/uuid.dart';

class DeviceSettings {
  String rootFolder;
  int backupPeriod;
  List<FolderBinding> basicItems;
  List<FolderBinding> locations;

  DeviceSettings({required this.rootFolder, required this.backupPeriod, required this.basicItems, required this.locations});
}

class FolderBinding {
  final String guid;
  String dir;
  String type;
  String? value;

  FolderBinding({required this.guid, required this.dir, required this.type, this.value});

  factory FolderBinding.create({String dir = '', String type = '', String? value = ''}) {
    return FolderBinding(
      guid: const Uuid().v4(),
      dir: dir,
      type: type,
      value: value,
    );
  }

  @override
  int get hashCode => Object.hash(dir, type, value);

  @override
  bool operator ==(Object other) {
    if (other is FolderBinding) {
      return dir == other.dir && type == other.type && value == other.value;
    }
    return false;
  }
}
