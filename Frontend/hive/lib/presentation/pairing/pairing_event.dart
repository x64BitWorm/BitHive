abstract class PairingEvent {}

class PairingShowEvent extends PairingEvent {
  final String token;
  final String beeIP;

  PairingShowEvent({required this.token, required this.beeIP});
}

class PairingDenyEvent extends PairingEvent {}

class PairingConnectEvent extends PairingEvent {}

class PairingDismissEvent extends PairingEvent {}

class PairingTokenReceivedEvent extends PairingEvent {
  final String token;

  PairingTokenReceivedEvent({required this.token});
}
