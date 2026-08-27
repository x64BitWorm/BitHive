abstract class PairingEvent {}

class PairingShowEvent extends PairingEvent {
  final String token;

  PairingShowEvent({required this.token});
}

class PairingDenyEvent extends PairingEvent {}

class PairingConnectEvent extends PairingEvent {}

class PairingDismissEvent extends PairingEvent {}

class PairingTokenReceivedEvent extends PairingEvent {
  final String token;

  PairingTokenReceivedEvent({required this.token});
}
