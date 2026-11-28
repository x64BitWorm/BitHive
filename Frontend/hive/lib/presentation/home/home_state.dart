import '../../models/device_short_info.dart';

abstract class HomeState {}

class HomeInitialState extends HomeState {
  final List<DeviceShortInfo> devices;
  final int sizeGb;
  final int filesCount;
  final bool isWritable;

  HomeInitialState({
    required this.devices,
    required this.sizeGb,
    required this.filesCount,
    required this.isWritable,
  });
}

class HomeErrorState extends HomeState {
  final String errorMessage;
  final bool isStartFailure;

  HomeErrorState({required this.errorMessage, this.isStartFailure = false});
}

class HomeAddDeviceState extends HomeState {}
