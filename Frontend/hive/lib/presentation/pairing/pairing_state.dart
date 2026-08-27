abstract class PairingState {}

class PairingInitialState extends PairingState {}

class PairingDisplayState extends PairingState {
  final String token;

  PairingDisplayState({required this.token});
}

class PairingDeniedState extends PairingState {}

class PairingConnectedState extends PairingState {}
