import 'package:bit_hive/presentation/permissions/permissions_event.dart';
import 'package:bit_hive/presentation/permissions/permissions_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import '../../services/permissions_service.dart';

class PermissionsBloc extends Bloc<PermissionsEvent, PermissionsState> {
  final PermissionsService permissionsService = getIt<PermissionsService>();

  PermissionsBloc() : super(PermissionsInitState()) {
    on<PermissionsInitEvent>((event, emit) async {
      var permissions = await permissionsService.getGrantedPermissions();
      if (permissions.allPermissionsGranted()) {
        emit(PermissionsSplashState());
      }

      emit(PermissionsButtonsState(
        requestFiles: !permissions.hasForFiles,
        requestNotifications: !permissions.hasForNotifications,
      ));
    });

    on<PermissionsFilesRequestedEvent>((event, emit) async {
      await permissionsService.requestFilePermission();
      add(PermissionsInitEvent());
    });

    on<PermissionsNotificationsRequestedEvent>((event, emit) async {
      await permissionsService.requestNotificationPermission();
      add(PermissionsInitEvent());
    });
  }
}
