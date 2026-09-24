class GrantedPermissions {
  final bool hasForFiles;
  final bool hasForNotifications;

  const GrantedPermissions({
    required this.hasForFiles,
    required this.hasForNotifications,
  });

  bool allPermissionsGranted() {
    return hasForFiles && hasForNotifications;
  }
}
