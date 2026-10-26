abstract class AddDeviceEvent {}

class AddDeviceStartEvent extends AddDeviceEvent {}

class AddDeviceApproveEvent extends AddDeviceEvent {
  final String token;
  final String beeIP;

  AddDeviceApproveEvent({required this.token, required this.beeIP});
}
