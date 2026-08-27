import 'package:permission_handler/permission_handler.dart';
import '../models/permissions_models.dart';

class PermissionsService {
  static Future<PermissionsService> init() async {
    return PermissionsService._();
  }

  PermissionsService._();

  Future<GrantedPermissions> getGrantedPermissions() async {
    var fileGranted = await Permission.manageExternalStorage.isGranted;
    return GrantedPermissions(
      hasForFiles: fileGranted,
    );
  }

  Future<bool> requestFilePermission() async {
    var status = await Permission.manageExternalStorage.request();
    return status.isGranted;
  }
}
