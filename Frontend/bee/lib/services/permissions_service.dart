import 'package:permission_handler/permission_handler.dart';
import '../models/permissions_models.dart';

class PermissionsService {
  static Future<PermissionsService> init() async {
    return PermissionsService._();
  }

  PermissionsService._();

  Future<GrantedPermissions> getGrantedPermissions() async {
    var fileGranted = await Permission.manageExternalStorage.isGranted;
    var notificationGranted = await Permission.notification.isGranted;
    return GrantedPermissions(
      hasForFiles: fileGranted,
      hasForNotifications: notificationGranted,
    );
  }

  Future<bool> requestFilePermission() async {
    var status = await Permission.manageExternalStorage.request();
    return status.isGranted;
  }

  Future<bool> requestNotificationPermission() async {
    var status = await Permission.notification.request();
    return status.isGranted;
  }
}
