import 'package:bit_hive/presentation/welcome/welcome_event.dart';
import 'package:bit_hive/presentation/welcome/welcome_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import '../../models/bridge_models.dart';
import '../../services/bridge_service.dart';

class WelcomeBloc extends Bloc<WelcomeEvent, WelcomeState> {
  final BridgeService bridgeService = getIt<BridgeService>();

  WelcomeBloc() : super(WelcomeInitialState()) {
    on<WelcomeConnectToHiveEvent>((event, emit) async {
      emit(WelcomeNavigateToConnectHiveState(label: "", loading: true));
      final result = await bridgeService.beeIsHostDetected(IsHostDetectedIn(address: event.address));
      emit(WelcomeHiveFoundState(found: result.active));
    });
  }
}
