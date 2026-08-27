abstract class WelcomeState {}

class WelcomeInitialState extends WelcomeState {}

class WelcomeNavigateToConnectHiveState extends WelcomeState {
  final String label;
  final bool loading;

  WelcomeNavigateToConnectHiveState({required this.label, required this.loading});
}

class WelcomeHiveFoundState extends WelcomeState {
  final bool found;

  WelcomeHiveFoundState({required this.found});
}
