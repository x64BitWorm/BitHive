import 'package:bit_hive/presentation/welcome/welcome_event.dart';
import 'package:bit_hive/presentation/welcome/welcome_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WelcomeBloc extends Bloc<WelcomeEvent, WelcomeState> {
  final SharedPreferences prefs;

  WelcomeBloc(this.prefs) : super(WelcomeInitialState()) {
    on<LetsStartEvent>((context, emit) async {
      emit(WelcomeCompletedState());
    });
  }
}
