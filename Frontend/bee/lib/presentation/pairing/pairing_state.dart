abstract class PairingState {}

class PairingInitialState extends PairingState {}

class PairingDisplayState extends PairingState {
  final String token;

  PairingDisplayState({required this.token});
}

class PairingLoadingState extends PairingState {}

class PairingToSplashState extends PairingState {}

class PairingErrorState extends PairingState {
  final String message;

  PairingErrorState({required this.message});
}
