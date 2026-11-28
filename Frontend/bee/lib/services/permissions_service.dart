import 'package:permission_handler/permission_handler.dart';
import '../models/permissions_models.dart';

class PermissionsService {
  static Future<PermissionsService> init() async {
    return PermissionsService._();
  }

  PermissionsService._();

  // Android below 11 has no "all files access": the plugin reports that
  // permission as restricted there, and the legacy storage permission is used instead.
  Future<bool> get _isLegacyStorage async {
    return (await Permission.manageExternalStorage.status).isRestricted;
  }

  Future<bool> get _hasFilePermission async {
    if (await _isLegacyStorage) {
      return Permission.storage.isGranted;
    }
    return Permission.manageExternalStorage.isGranted;
  }

  Future<GrantedPermissions> getGrantedPermissions() async {
    var fileGranted = await _hasFilePermission;
    var notificationGranted = await Permission.notification.isGranted;
    return GrantedPermissions(
      hasForFiles: fileGranted,
      hasForNotifications: notificationGranted,
    );
  }

  Future<bool> requestFilePermission() async {
    if (await _isLegacyStorage) {
      return (await Permission.storage.request()).isGranted;
    }
    var status = await Permission.manageExternalStorage.request();
    return status.isGranted;
  }

  Future<bool> requestNotificationPermission() async {
    var status = await Permission.notification.request();
    return status.isGranted;
  }
}
