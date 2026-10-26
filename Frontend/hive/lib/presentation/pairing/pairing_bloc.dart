import 'package:bit_hive/services/bridge_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import 'pairing_event.dart';
import 'pairing_state.dart';

class PairingBloc extends Bloc<PairingEvent, PairingState> {
  final BridgeService bridgeService = getIt<BridgeService>();

  PairingBloc() : super(PairingInitialState()) {
    on<PairingShowEvent>((event, emit) {
      emit(PairingDisplayState(token: event.token, beeIP: event.beeIP));
    });

    on<PairingDenyEvent>((event, emit) {
      bridgeService.newDevicePutInput(false);
      emit(PairingDeniedState());
    });

    on<PairingConnectEvent>((event, emit) {
      bridgeService.newDevicePutInput(true);
      emit(PairingConnectedState());
    });

    on<PairingDismissEvent>((event, emit) {
      emit(PairingInitialState());
    });
  }
}
