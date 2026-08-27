abstract class AddDeviceState {}

class AddDeviceInitialState extends AddDeviceState {}

class AddDeviceApproveState extends AddDeviceState {
  final String token;

  AddDeviceApproveState({required this.token});
}
