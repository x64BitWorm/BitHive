abstract class AddDeviceState {}

class AddDeviceInitialState extends AddDeviceState {}

class AddDeviceApproveState extends AddDeviceState {
  final String token;
  final String beeIP;

  AddDeviceApproveState({required this.token, required this.beeIP});
}
