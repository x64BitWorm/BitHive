import 'package:bit_hive/models/settings_model.dart';
import 'package:bit_hive/presentation/pairing/pairing_event.dart';
import 'package:bit_hive/presentation/pairing/pairing_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import '../../services/bridge_service.dart';
import '../../services/settings_service.dart';

class PairingBloc extends Bloc<PairingEvent, PairingState> {
  final BridgeService bridgeService = getIt<BridgeService>();
  final SettingsService settingsService = getIt<SettingsService>();

  bool _answered = false;
  bool _denied = false;

  PairingBloc() : super(PairingInitialState()) {
    on<PairingInitEvent>((event, emit) async {
      _answered = false;
      _denied = false;
      bridgeService.beeConnectStartListener((token) {
        if (!isClosed) {
          add(PairingTokenReceivedEvent(token: token));
        }
      });

      final error = await bridgeService.beeFlowSignup();
      if (isClosed) {
        return;
      }

      if (_denied) {
        emit(PairingToSplashState());
        return;
      }
      if (error != null) {
        emit(PairingErrorState(message: error));
        return;
      }

      await settingsService.setSettings(SettingsModel(hiveSetUp: true));
      if (!isClosed) {
        emit(PairingToSplashState());
      }
    });

    on<PairingConnectEvent>((event, emit) {
      if (_answered) {
        return;
      }
      _answered = true;
      emit(PairingLoadingState());
      bridgeService.beeConnectPutInput(true);
    });

    on<PairingDenyEvent>((event, emit) {
      if (_answered) {
        return;
      }
      _answered = true;
      _denied = true;
      emit(PairingLoadingState());
      bridgeService.beeConnectPutInput(false);
    });

    on<PairingTokenReceivedEvent>((event, emit) {
      emit(PairingDisplayState(token: event.token));
    });
  }
}
