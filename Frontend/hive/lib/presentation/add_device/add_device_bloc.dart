import 'package:bit_hive/services/bridge_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import 'add_device_event.dart';
import 'add_device_state.dart';

class AddDeviceBloc extends Bloc<AddDeviceEvent, AddDeviceState> {
  final BridgeService bridgeService = getIt<BridgeService>();

  AddDeviceBloc() : super(AddDeviceInitialState()) {
    on<AddDeviceStartEvent>((context, emit) async {
      bridgeService.newDeviceStartListener((token, beeIP) {
        add(AddDeviceApproveEvent(token: token, beeIP: beeIP));
      });
    });

    on<AddDeviceApproveEvent>((context, emit) async {
      emit(AddDeviceApproveState(token: context.token, beeIP: context.beeIP));
    });
  }
}
