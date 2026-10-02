abstract class WelcomeEvent {}

class WelcomeConnectToHiveEvent extends WelcomeEvent {
  final String address;

  WelcomeConnectToHiveEvent({required this.address});
}
