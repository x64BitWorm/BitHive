import 'package:bit_hive/models/settings_model.dart';
import 'package:bit_hive/presentation/splash/splash_event.dart';
import 'package:bit_hive/presentation/splash/splash_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import '../../services/bridge_service.dart';
import '../../services/permissions_service.dart';
import '../../services/settings_service.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  final SettingsService settingsService = getIt<SettingsService>();
  final PermissionsService permissionsService = getIt<PermissionsService>();
  final BridgeService bridgeService = getIt<BridgeService>();

  SplashBloc() : super(SplashInitialState()) {
    on<SplashShowEvent>((event, emit) async {
      var settings = await settingsService.getSettings();
      if (!settings.isInitialized()) {
        final hiveAdded = bridgeService.beeIsStarted().active &&
            bridgeService.beeIsHiveAdded().active;
        if (!hiveAdded) {
          emit(SplashRouteWelcomeState());
          return;
        }

        await settingsService.setSettings(SettingsModel(hiveSetUp: true));
      }

      var permissions = await permissionsService.getGrantedPermissions();
      if (!permissions.allPermissionsGranted()) {
        emit(SplashRoutePermissionsState());
        return;
      }

      emit(SplashRouteMainState());
    });
  }
}
