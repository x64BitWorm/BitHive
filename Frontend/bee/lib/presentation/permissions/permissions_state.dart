abstract class PermissionsState {}

class PermissionsInitState extends PermissionsState {}

class PermissionsButtonsState extends PermissionsState {
  final bool requestFiles;
  final bool requestNotifications;

  PermissionsButtonsState({required this.requestFiles, required this.requestNotifications});
}

class PermissionsSplashState extends PermissionsState {}
