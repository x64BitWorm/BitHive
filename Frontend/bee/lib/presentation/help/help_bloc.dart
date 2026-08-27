import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import '../../services/bridge_service.dart';
import 'help_event.dart';
import 'help_state.dart';

class HelpBloc extends Bloc<HelpEvent, HelpState> {
  final BridgeService bridgeService = getIt<BridgeService>();

  HelpBloc() : super(HelpInitialState());
}
