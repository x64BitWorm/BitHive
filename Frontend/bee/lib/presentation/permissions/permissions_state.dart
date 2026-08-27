abstract class PermissionsState {}

class PermissionsInitState extends PermissionsState {}

class PermissionsButtonsState extends PermissionsState {
  final bool requestFiles;

  PermissionsButtonsState({required this.requestFiles});
}

class PermissionsSplashState extends PermissionsState {}
