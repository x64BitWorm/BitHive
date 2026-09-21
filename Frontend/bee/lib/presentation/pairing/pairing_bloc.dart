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

  PairingBloc() : super(PairingInitialState()) {
    on<PairingInitEvent>((event, emit) async {
      bridgeService.beeConnectStartListener((token) {
        if (!isClosed) {
          add(PairingTokenReceivedEvent(token: token));
        }
      });
      var error = await bridgeService.beeFlowSignup();
      if (error != null) {
        emit(PairingErrorState(message: error));
      }
    });

    on<PairingConnectEvent>((event, emit) async {
      bridgeService.beeConnectPutInput(true);
      await _redirectToHome(emit);
    });

    on<PairingDenyEvent>((event, emit) async {
      bridgeService.beeConnectPutInput(false);
      await _redirectToHome(emit);
    });

    on<PairingTokenReceivedEvent>((event, emit) {
      emit(PairingDisplayState(token: event.token));
    });
  }

  Future<void> _redirectToHome(Emitter<PairingState> emit) async {
    emit(PairingLoadingState());
    await Future.delayed(Duration(seconds: 10));
    var result = bridgeService.beeIsHiveAdded();
    if (result.active) {
      settingsService.setSettings(
          SettingsModel(hiveSetUp: true)
      );
    }
    if (!isClosed) {
      emit(PairingToSplashState());
    }
  }
}
