abstract class PairingState {}

class PairingInitialState extends PairingState {}

class PairingDisplayState extends PairingState {
  final String token;
  final String beeIP;

  PairingDisplayState({required this.token, required this.beeIP});
}

class PairingDeniedState extends PairingState {}

class PairingConnectedState extends PairingState {}
