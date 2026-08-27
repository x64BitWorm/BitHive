abstract class AddDeviceEvent {}

class AddDeviceStartEvent extends AddDeviceEvent {}

class AddDeviceApproveEvent extends AddDeviceEvent {
  final String token;

  AddDeviceApproveEvent({required this.token});
}
