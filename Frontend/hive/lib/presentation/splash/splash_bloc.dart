import 'package:bit_hive/presentation/splash/splash_event.dart';
import 'package:bit_hive/presentation/splash/splash_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import '../../services/settings_service.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  final SettingsService settingsService = getIt<SettingsService>();

  SplashBloc() : super(SplashInitialState()) {
    on<SplashShowEvent>((event, emit) async {
      var settings = await settingsService.getSettings();
      if (!settings.isInitialized()) {
        emit(SplashRouteWelcomeState());
        return;
      }

      emit(SplashRouteMainState());
    });
  }
}
