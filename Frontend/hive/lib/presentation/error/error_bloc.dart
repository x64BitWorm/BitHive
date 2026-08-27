import 'package:flutter_bloc/flutter_bloc.dart';

import 'error_event.dart';
import 'error_state.dart';

class ErrorBloc extends Bloc<ErrorEvent, ErrorState> {
  ErrorBloc() : super(ErrorHiddenState()) {
    on<ShowErrorEvent>((event, emit) {
      emit(ErrorDisplayState(
        title: event.title,
        message: event.message,
        isFatal: event.isFatal,
      ));
    });

    on<DismissErrorEvent>((event, emit) {
      emit(ErrorHiddenState());
    });
  }
}
