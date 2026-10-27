import 'package:flutter_bloc/flutter_bloc.dart';

import 'syncback_event.dart';
import 'syncback_state.dart';

class SyncbackBloc extends Bloc<SyncbackEvent, SyncbackState> {
  SyncbackBloc() : super(SyncbackState()) {
    on<SyncbackOpenedEvent>((event, emit) async {
      emit(SyncbackState());
    });
  }
}
